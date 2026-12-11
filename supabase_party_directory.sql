create table public.parties (
 registry_no integer primary key, name text not null unique, official_source text not null, logo_url text, registry_status text not null default 'registered', source_checked_on date not null
);
alter table public.parties enable row level security;
revoke all on public.parties from anon,authenticated;
grant select on public.parties to anon,authenticated;
create policy "read public party directory" on public.parties for select to anon,authenticated using (true);
alter table public.politicians add column if not exists party_basis text;
alter table public.politicians add column if not exists monitoring_enabled boolean generated always as (coalesce(office_type in ('總統','副總統','縣市首長','立法委員'),false)) stored;
create table public.politician_engagements (
 politician_id uuid not null references public.politicians(id) on delete cascade,
 user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 kind text not null check(kind in ('like','follow')),
 created_at timestamptz not null default now(),
 primary key(user_id,politician_id,kind)
);
alter table public.politician_engagements enable row level security;
revoke all on public.politician_engagements from anon,authenticated;
grant select,delete on public.politician_engagements to authenticated;
grant insert(politician_id,kind) on public.politician_engagements to authenticated;
create policy "private own engagement" on public.politician_engagements for select to authenticated using (user_id=(select auth.uid()));
create policy "member engagement allowed role" on public.politician_engagements for insert to authenticated with check (
 user_id=(select auth.uid()) and coalesce(auth.jwt()->>'is_anonymous','false')='false'
 and coalesce(auth.jwt()->>'email','')<>'' and
 exists(select 1 from public.politicians p where p.id=politician_id and (kind='like' or p.monitoring_enabled))
);
create policy "remove own engagement" on public.politician_engagements for delete to authenticated using (user_id=(select auth.uid()));
create index politician_engagements_person on public.politician_engagements(politician_id);
