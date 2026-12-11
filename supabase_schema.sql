-- Political records: UUID schema, private submission queue, moderated public content.
-- Apply through the Supabase migration system; do not rerun the original prototype SQL.
create table if not exists public.politicians (
 id uuid primary key default gen_random_uuid(), name text not null, office_type text,
 region text, party text, current_title text, bio text
);
create table if not exists public.events (
 id uuid primary key default gen_random_uuid(), politician_id uuid references public.politicians(id),
 title text not null, occurred_on date, description text, verification_status text,
 publish_status text default 'pending_review'
);
create table if not exists public.event_sources (
 id uuid primary key default gen_random_uuid(), event_id uuid references public.events(id),
 source_type text, title text, url text
);
alter table public.politicians add column if not exists source_url text, add column if not exists source_checked_on date, add column if not exists office_status text, add column if not exists term_start date, add column if not exists term_end date;
alter table public.events add column if not exists created_at timestamptz default now(), add column if not exists category text, add column if not exists legal_status text, add column if not exists reviewed_at timestamptz;
alter table public.politicians enable row level security;
alter table public.events enable row level security;
alter table public.event_sources enable row level security;
create or replace function public.is_site_admin() returns boolean language sql stable security invoker set search_path = '' as $$
 select coalesce((auth.jwt()->'app_metadata'->>'site_role')='admin' and (auth.jwt()->>'aal')='aal2', false)
$$;
revoke all on function public.is_site_admin() from public, anon;
grant execute on function public.is_site_admin() to authenticated;

drop policy if exists "public read politicians" on public.politicians;
create policy "public read politicians" on public.politicians for select to anon,authenticated using (true);
drop policy if exists "public read events" on public.events;
create policy "published events only" on public.events for select to anon,authenticated using (publish_status='published' and reviewed_at is not null);
create policy "admin events" on public.events for all to authenticated using ((select public.is_site_admin())) with check ((select public.is_site_admin()));
create policy "published sources only" on public.event_sources for select to anon,authenticated using (exists (select 1 from public.events e where e.id=event_id and e.publish_status='published' and e.reviewed_at is not null));
create policy "admin sources" on public.event_sources for all to authenticated using ((select public.is_site_admin())) with check ((select public.is_site_admin()));
create policy "admin politicians" on public.politicians for all to authenticated using ((select public.is_site_admin())) with check ((select public.is_site_admin()));
revoke all on public.politicians,public.events,public.event_sources from anon,authenticated;
grant select on public.politicians,public.events,public.event_sources to anon,authenticated;
grant insert,update,delete on public.politicians,public.events,public.event_sources to authenticated;

create table public.comments (
 id uuid primary key default gen_random_uuid(),
 politician_id uuid not null references public.politicians(id) on delete cascade,
 parent_id uuid references public.comments(id) on delete cascade,
 nickname text not null check (char_length(nickname) between 2 and 40),
 content text not null check (char_length(content) between 1 and 2000),
 status text not null default 'published' check (status in ('published','hidden')),
 like_count integer not null default 0 check (like_count>=0),
 created_at timestamptz not null default now()
);
create table public.submissions (
 id uuid primary key default gen_random_uuid(),
 submitter_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 politician_id uuid not null references public.politicians(id),
 kind text not null check (kind in ('event','comment','report','correction')),
 parent_comment_id uuid references public.comments(id),
 target_comment_id uuid references public.comments(id),
 target_event_id uuid references public.events(id),
 nickname text not null check (char_length(nickname) between 2 and 40),
 title text check (char_length(title)<=160),
 body text not null check (char_length(body) between 1 and 4000),
 source_url text check (source_url is null or (char_length(source_url)<=2048 and source_url ~ '^https://[^[:space:]]+$')),
 occurred_on date,
 category text check (category is null or category in ('公開發言','政策與政見','公共支出','司法案件','其他公共事件')),
 status text not null default 'pending' check (status in ('pending','approved','rejected','handled')),
 created_at timestamptz not null default now(),
 reviewed_at timestamptz,
 check (kind <> 'event' or (title is not null and char_length(btrim(title))>0 and source_url is not null)),
 check (kind <> 'comment' or char_length(body)<=2000),
 check (kind in ('report','correction') or (target_comment_id is null and target_event_id is null)),
 check (kind not in ('report','correction') or ((target_comment_id is not null)::int+(target_event_id is not null)::int=1)),
 check (parent_comment_id is null or kind='comment')
);
create table public.review_actions (
 id uuid primary key default gen_random_uuid(),
 submission_id uuid references public.submissions(id) on delete set null,
 reviewer_id uuid not null references auth.users(id),
 decision text not null,
 reason text not null check (char_length(reason) between 3 and 4000),
 created_at timestamptz not null default now()
);
create table public.corrections (
 id uuid primary key default gen_random_uuid(),
 event_id uuid not null references public.events(id) on delete cascade,
 note text not null check (char_length(note) between 1 and 4000),
 created_at timestamptz not null default now()
);
create table public.comment_reactions (
 comment_id uuid not null references public.comments(id) on delete cascade,
 user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 created_at timestamptz not null default now(),
 primary key(comment_id,user_id)
);
alter table public.comments enable row level security;
alter table public.submissions enable row level security;
alter table public.review_actions enable row level security;
alter table public.corrections enable row level security;
alter table public.comment_reactions enable row level security;
revoke all on public.comments,public.submissions,public.review_actions,public.corrections,public.comment_reactions from anon,authenticated;
grant select on public.comments,public.corrections to anon,authenticated;
grant insert,update on public.comments to authenticated;
grant insert on public.corrections to authenticated;
grant select on public.submissions,public.review_actions,public.comment_reactions to authenticated;
grant insert(politician_id,kind,parent_comment_id,target_comment_id,target_event_id,nickname,title,body,source_url,occurred_on,category) on public.submissions to authenticated;
grant update(status,reviewed_at) on public.submissions to authenticated;
grant insert on public.review_actions to authenticated;
grant insert(comment_id),delete on public.comment_reactions to authenticated;
create policy "published comments" on public.comments for select to anon,authenticated using (status='published');
create policy "admin read comments" on public.comments for select to authenticated using ((select public.is_site_admin()));
create policy "admin insert comments" on public.comments for insert to authenticated with check ((select public.is_site_admin()));
create policy "admin update comments" on public.comments for update to authenticated using ((select public.is_site_admin())) with check ((select public.is_site_admin()));
create policy "own submissions" on public.submissions for select to authenticated using (submitter_id=(select auth.uid()) or (select public.is_site_admin()));
create policy "member submit pending" on public.submissions for insert to authenticated with check (submitter_id=(select auth.uid()) and status='pending' and reviewed_at is null and coalesce(auth.jwt()->>'is_anonymous','false')='false' and coalesce(auth.jwt()->>'email','')<>'');
create policy "admin review submissions" on public.submissions for update to authenticated using ((select public.is_site_admin())) with check ((select public.is_site_admin()));
create policy "admin read audit" on public.review_actions for select to authenticated using ((select public.is_site_admin()));
create policy "admin write audit" on public.review_actions for insert to authenticated with check ((select public.is_site_admin()) and reviewer_id=(select auth.uid()));
create policy "public corrections" on public.corrections for select to anon,authenticated using (exists(select 1 from public.events e where e.id=event_id and e.publish_status='published' and e.reviewed_at is not null));
create policy "admin insert corrections" on public.corrections for insert to authenticated with check ((select public.is_site_admin()));
create policy "own reactions" on public.comment_reactions for select to authenticated using (user_id=(select auth.uid()));
create policy "member like visible comment" on public.comment_reactions for insert to authenticated with check (user_id=(select auth.uid()) and coalesce(auth.jwt()->>'is_anonymous','false')='false' and coalesce(auth.jwt()->>'email','')<>'' and exists(select 1 from public.comments c where c.id=comment_id and c.status='published'));
create policy "member remove own reaction" on public.comment_reactions for delete to authenticated using (user_id=(select auth.uid()));
create index submissions_owner_recent on public.submissions(submitter_id,created_at desc);
create index submissions_queue on public.submissions(status,created_at);
create index comments_person_recent on public.comments(politician_id,created_at desc);
create index events_person_public on public.events(politician_id,publish_status,created_at desc);
create index event_sources_event on public.event_sources(event_id);
create index corrections_event on public.corrections(event_id);
create schema if not exists private;
revoke all on schema private from public,anon,authenticated;
create or replace function private.limit_submission() returns trigger language plpgsql security invoker set search_path = '' as $$
begin
 perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(new.submitter_id::text,0));
 if (select count(*) from public.submissions where submitter_id=new.submitter_id and created_at>now()-interval '1 hour')>=10 then raise exception 'Submission limit reached; try again later'; end if;
 if new.parent_comment_id is not null and not exists(select 1 from public.comments c where c.id=new.parent_comment_id and c.politician_id=new.politician_id and c.status='published') then raise exception 'Invalid reply target'; end if;
 if new.target_comment_id is not null and not exists(select 1 from public.comments c where c.id=new.target_comment_id and c.politician_id=new.politician_id and c.status='published') then raise exception 'Invalid comment target'; end if;
 if new.target_event_id is not null and not exists(select 1 from public.events e where e.id=new.target_event_id and e.politician_id=new.politician_id and e.publish_status='published' and e.reviewed_at is not null) then raise exception 'Invalid event target'; end if;
 return new;
end $$;
revoke all on function private.limit_submission() from public,anon,authenticated;
create trigger limit_submission before insert on public.submissions for each row execute function private.limit_submission();
create or replace function private.count_reaction() returns trigger language plpgsql security definer set search_path = '' as $$
begin
 if tg_op='INSERT' then update public.comments set like_count=like_count+1 where id=new.comment_id; return new;
 else update public.comments set like_count=greatest(like_count-1,0) where id=old.comment_id; return old; end if;
end $$;
revoke all on function private.count_reaction() from public,anon,authenticated;
create trigger count_reaction after insert or delete on public.comment_reactions for each row execute function private.count_reaction();

create or replace function public.review_submission(p_id uuid,p_decision text,p_note text,p_public_note text default null,p_legal_status text default null) returns void language plpgsql security invoker set search_path = '' as $$
declare s public.submissions%rowtype; eid uuid;
begin
 if not public.is_site_admin() then raise exception 'Administrator with MFA required'; end if;
 if p_decision not in ('approve','reject','hide') or char_length(btrim(coalesce(p_note,'')))<3 then raise exception 'Decision and review reason required'; end if;
 select * into s from public.submissions where id=p_id and status='pending' for update;
 if not found then raise exception 'Pending item not found'; end if;
 if p_decision='approve' and s.kind='event' then
   if s.source_url is null then raise exception 'Source required'; end if;
   if s.category='司法案件' and coalesce(p_legal_status,'') not in ('偵查中','不起訴','起訴','審理中','未定讞','有罪定讞','無罪定讞','其他／待補充') then raise exception 'Legal status required'; end if;
   insert into public.events(politician_id,title,occurred_on,description,category,legal_status,verification_status,publish_status,reviewed_at)
   values(s.politician_id,s.title,s.occurred_on,s.body,s.category,case when s.category='司法案件' then p_legal_status else null end,'source_checked','published',now()) returning id into eid;
   insert into public.event_sources(event_id,source_type,title,url) values(eid,'submitted_source','人工核對來源',s.source_url);
 elsif p_decision='approve' and s.kind='comment' then
   if s.parent_comment_id is not null and not exists(select 1 from public.comments where id=s.parent_comment_id and politician_id=s.politician_id and status='published') then raise exception 'Reply parent unavailable'; end if;
   insert into public.comments(politician_id,parent_id,nickname,content) values(s.politician_id,s.parent_comment_id,s.nickname,s.body);
 elsif p_decision='approve' and s.kind='correction' then
   if s.target_event_id is null or char_length(btrim(coalesce(p_public_note,'')))<1 then raise exception 'Public reviewed correction note required'; end if;
   insert into public.corrections(event_id,note) values(s.target_event_id,p_public_note);
 elsif p_decision='hide' and s.kind in ('report','correction') then
   if s.target_event_id is not null then update public.events set publish_status='hidden' where id=s.target_event_id;
   else update public.comments set status='hidden' where id=s.target_comment_id; end if;
 elsif p_decision<>'reject' then raise exception 'Invalid decision for this item'; end if;
 update public.submissions set status=case when p_decision='reject' then 'rejected' when s.kind in ('report','correction') then 'handled' else 'approved' end, reviewed_at=now() where id=p_id;
 insert into public.review_actions(submission_id,reviewer_id,decision,reason) values(p_id,auth.uid(),p_decision,p_note);
end $$;
revoke all on function public.review_submission(uuid,text,text,text,text) from public,anon;
grant execute on function public.review_submission(uuid,text,text,text,text) to authenticated;
