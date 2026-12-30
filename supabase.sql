-- Выполни этот SQL в Supabase → SQL Editor → New query
create table if not exists public.rooms (
  code text primary key,
  status text not null default 'lobby',
  question text not null default '',
  answer text not null default '',
  question_no integer not null default -1,
  host_token text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.players (
  id uuid primary key default gen_random_uuid(),
  room_code text not null references public.rooms(code) on delete cascade,
  nickname text not null,
  score integer not null default 0,
  buzzed_at timestamptz,
  created_at timestamptz not null default now()
);

alter table public.rooms enable row level security;
alter table public.players enable row level security;

-- MVP-политики для тестовой вечеринки. Не использовать так для публичного коммерческого запуска:
create policy "rooms readable by everyone" on public.rooms for select using (true);
create policy "rooms can be created by everyone" on public.rooms for insert with check (true);
create policy "rooms can be updated by everyone" on public.rooms for update using (true) with check (true);
create policy "players readable by everyone" on public.players for select using (true);
create policy "players can join by everyone" on public.players for insert with check (true);
create policy "players can be updated by everyone" on public.players for update using (true) with check (true);

-- Включаем Realtime для синхронизации экранов
alter publication supabase_realtime add table public.rooms;
alter publication supabase_realtime add table public.players;
