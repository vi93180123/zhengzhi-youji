-- Additional moderation and member protections.
alter table public.events add column if not exists evidence_score smallint check(evidence_score between 0 and 5);
alter table public.events add constraint published_event_evidence_check check (publish_status <> 'published' or (coalesce(evidence_score,0)>=3 and reviewed_at is not null));
alter table public.review_actions add column if not exists evidence_score smallint check(evidence_score between 0 and 5);
alter table public.review_actions add column if not exists target_event_id uuid references public.events(id) on delete set null;
alter table public.submissions drop constraint if exists submissions_status_check;
alter table public.submissions add constraint submissions_status_check check (status in ('pending','approved','rejected','handled','withdrawn'));
create policy "withdraw own pending submission" on public.submissions for update to authenticated using(submitter_id=(select auth.uid()) and status='pending') with check(submitter_id=(select auth.uid()) and status='withdrawn' and reviewed_at is null);
create table public.comment_ownership (
 comment_id uuid primary key references public.comments(id) on delete cascade,
 user_id uuid not null references auth.users(id) on delete cascade
);
alter table public.comment_ownership enable row level security;
revoke all on public.comment_ownership from public,anon,authenticated;
grant select,insert on public.comment_ownership to authenticated;
create policy "own comment mapping" on public.comment_ownership for select to authenticated using(user_id=(select auth.uid()) or (select public.is_site_admin()));
create policy "reviewer creates comment mapping" on public.comment_ownership for insert to authenticated with check((select public.is_site_admin()));
revoke update on public.comments from anon,authenticated;
grant update(status) on public.comments to authenticated;
create policy "member hides own comment" on public.comments for update to authenticated using(status='published' and exists(select 1 from public.comment_ownership m where m.comment_id=comments.id and m.user_id=(select auth.uid()))) with check(status='hidden' and exists(select 1 from public.comment_ownership m where m.comment_id=comments.id and m.user_id=(select auth.uid())));
-- Read actual Auth confirmation, not user-editable profile metadata. Trigger-only, non-exposed schema.
create or replace function private.require_verified_member() returns trigger language plpgsql security definer set search_path='' as $$
declare owner_id uuid;
begin
 owner_id=coalesce((pg_catalog.to_jsonb(new)->>'submitter_id')::uuid,(pg_catalog.to_jsonb(new)->>'user_id')::uuid);
 if auth.uid() is null or owner_id is distinct from auth.uid() or not exists(select 1 from auth.users u where u.id=owner_id and u.email_confirmed_at is not null) then
   raise exception 'Verified email account required';
 end if;
 return new;
end $$;
revoke all on function private.require_verified_member() from public,anon,authenticated;
create trigger verify_submission_member before insert on public.submissions for each row execute function private.require_verified_member();
create trigger verify_comment_reaction_member before insert on public.comment_reactions for each row execute function private.require_verified_member();
create trigger verify_politician_engagement_member before insert on public.politician_engagements for each row execute function private.require_verified_member();
create or replace function private.limit_submission() returns trigger language plpgsql security invoker set search_path='' as $$
begin
 perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(new.submitter_id::text,0));
 if (select count(*) from public.submissions where submitter_id=new.submitter_id and created_at>now()-interval '1 hour')>=10 then raise exception 'Submission limit reached; try again later'; end if;
 if new.kind='event' and not exists(select 1 from public.politicians p where p.id=new.politician_id and p.monitoring_enabled) then raise exception 'Event submissions restricted to tracked office roles'; end if;
 if new.parent_comment_id is not null and not exists(select 1 from public.comments c where c.id=new.parent_comment_id and c.politician_id=new.politician_id and c.status='published') then raise exception 'Invalid reply target'; end if;
 if new.target_comment_id is not null and not exists(select 1 from public.comments c where c.id=new.target_comment_id and c.politician_id=new.politician_id and c.status='published') then raise exception 'Invalid comment target'; end if;
 if new.target_event_id is not null and not exists(select 1 from public.events e where e.id=new.target_event_id and e.politician_id=new.politician_id and e.publish_status='published' and e.reviewed_at is not null) then raise exception 'Invalid event target'; end if;
 return new;
end $$;
create or replace function public.review_submission_v2(p_id uuid,p_decision text,p_note text,p_public_note text default null,p_legal_status text default null,p_evidence_score smallint default null) returns void language plpgsql security invoker set search_path='' as $$
declare s public.submissions%rowtype; eid uuid; cid uuid;
begin
 if not public.is_site_admin() then raise exception 'Administrator with MFA required'; end if;
 if p_decision not in ('approve','reject','hide') or char_length(btrim(coalesce(p_note,'')))<3 then raise exception 'Decision and review reason required'; end if;
 if p_evidence_score is not null and (p_evidence_score<0 or p_evidence_score>5) then raise exception 'Evidence score outside range'; end if;
 select * into s from public.submissions where id=p_id and status='pending' for update;
 if not found then raise exception 'Pending item not found'; end if;
 if p_decision='approve' and s.kind='event' then
   if not exists(select 1 from public.politicians p where p.id=s.politician_id and p.monitoring_enabled) then raise exception 'Event outside tracked scope'; end if;
   if s.source_url is null or coalesce(p_evidence_score,0)<3 then raise exception 'Verified source and sufficient evidence required'; end if;
   if s.category='司法案件' and coalesce(p_legal_status,'') not in ('偵查中','不起訴','起訴','審理中','未定讞','有罪定讞','無罪定讞','其他／待補充') then raise exception 'Legal status required'; end if;
   insert into public.events(politician_id,title,occurred_on,description,category,legal_status,verification_status,publish_status,reviewed_at,evidence_score)
   values(s.politician_id,s.title,s.occurred_on,s.body,s.category,case when s.category='司法案件' then p_legal_status else null end,'source_checked','published',now(),p_evidence_score) returning id into eid;
   insert into public.event_sources(event_id,source_type,title,url) values(eid,'submitted_source','人工核對來源',s.source_url);
 elsif p_decision='approve' and s.kind='comment' then
   if s.parent_comment_id is not null and not exists(select 1 from public.comments where id=s.parent_comment_id and politician_id=s.politician_id and status='published') then raise exception 'Reply parent unavailable'; end if;
   insert into public.comments(politician_id,parent_id,nickname,content) values(s.politician_id,s.parent_comment_id,s.nickname,s.body) returning id into cid;
   insert into public.comment_ownership(comment_id,user_id) values(cid,s.submitter_id);
 elsif p_decision='approve' and s.kind='correction' then
   if s.target_event_id is null or char_length(btrim(coalesce(p_public_note,'')))<1 then raise exception 'Public reviewed correction note required'; end if;
   insert into public.corrections(event_id,note) values(s.target_event_id,p_public_note);
 elsif p_decision='hide' and s.kind in ('report','correction') then
   if s.target_event_id is not null then update public.events set publish_status='hidden' where id=s.target_event_id;
   else update public.comments set status='hidden' where id=s.target_comment_id; end if;
 elsif p_decision<>'reject' then raise exception 'Invalid decision for this item'; end if;
 update public.submissions set status=case when p_decision='reject' then 'rejected' when s.kind in ('report','correction') then 'handled' else 'approved' end, reviewed_at=now() where id=p_id;
 insert into public.review_actions(submission_id,reviewer_id,decision,reason,evidence_score,target_event_id) values(p_id,auth.uid(),p_decision,p_note,case when s.kind='event' then p_evidence_score else null end,coalesce(eid,s.target_event_id));
end $$;
revoke all on function public.review_submission_v2(uuid,text,text,text,text,smallint) from public,anon;
grant execute on function public.review_submission_v2(uuid,text,text,text,text,smallint) to authenticated;
revoke all on function public.review_submission(uuid,text,text,text,text) from public,anon,authenticated;
create or replace function public.review_draft_event(p_id uuid,p_decision text,p_note text,p_evidence_score smallint) returns void language plpgsql security invoker set search_path='' as $$
declare e public.events%rowtype;
begin
 if not public.is_site_admin() then raise exception 'Administrator with MFA required'; end if;
 if p_decision not in ('approve','reject') or char_length(btrim(coalesce(p_note,'')))<3 or p_evidence_score is null or p_evidence_score not between 0 and 5 then raise exception 'Invalid review decision'; end if;
 select * into e from public.events where id=p_id and publish_status='pending_review' for update;
 if not found then raise exception 'Pending draft not found'; end if;
 if p_decision='approve' then
 if p_evidence_score<3 or not exists(select 1 from public.event_sources s where s.event_id=e.id and s.url ~ '^https://') or not exists(select 1 from public.politicians p where p.id=e.politician_id and p.monitoring_enabled) then raise exception 'Evidence and tracked office required'; end if;
 if e.category='司法案件' and coalesce(e.legal_status,'') not in ('偵查中','不起訴','起訴','審理中','未定讞','有罪定讞','無罪定讞','其他／待補充') then raise exception 'Legal status required'; end if;
 end if;
 update public.events set publish_status=case when p_decision='approve' then 'published' else 'hidden' end,verification_status=case when p_decision='approve' then 'source_checked' else 'rejected' end,reviewed_at=now(),evidence_score=p_evidence_score where id=p_id;
 insert into public.review_actions(target_event_id,reviewer_id,decision,reason,evidence_score) values(p_id,auth.uid(),p_decision,p_note,p_evidence_score);
end $$;
revoke all on function public.review_draft_event(uuid,text,text,smallint) from public,anon;
grant execute on function public.review_draft_event(uuid,text,text,smallint) to authenticated;
