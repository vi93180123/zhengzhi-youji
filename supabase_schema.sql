-- 政治有跡 Phase 1 - 3 張表 (如果你之前已經跑過，不用再跑)
create table if not exists public.politicians (
  id bigint generated always as identity primary key,
  name text not null,
  title text not null,
  county_city text,
  party text,
  term_start date,
  term_end date,
  status text default '現任',
  created_at timestamptz default now()
);
create table if not exists public.events (
  id bigint generated always as identity primary key,
  politician_id bigint references public.politicians(id) on delete cascade,
  title text not null,
  category text,
  event_date date,
  description text,
  evidence_url text,
  verification_status text default '待查證',
  created_at timestamptz default now()
);
create table if not exists public.comments (
  id bigint generated always as identity primary key,
  politician_id bigint references public.politicians(id) on delete cascade,
  nickname text not null,
  content text not null,
  status text default '待審核',
  created_at timestamptz default now()
);
alter table public.politicians enable row level security;
alter table public.events enable row level security;
alter table public.comments enable row level security;
drop policy if exists "public read politicians" on public.politicians;
create policy "public read politicians" on public.politicians for select using (true);
drop policy if exists "public read events" on public.events;
create policy "public read events" on public.events for select using (true);
drop policy if exists "public read comments" on public.comments;
create policy "public read comments" on public.comments for select using (true);
