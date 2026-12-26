-- Sectors of Eternity: Multiversen 2 bis 10.
-- Im Supabase SQL Editor des bestehenden Projekts einmal ausführen.
-- Die bestehende Tabelle public.game_saves (Multiversum 1) bleibt unverändert.
begin;

create table if not exists public.game_multiverse_saves (
  user_id uuid not null references auth.users(id) on delete cascade,
  multiverse smallint not null check (multiverse between 2 and 10),
  save_data jsonb not null,
  game_version text not null default '4.61',
  updated_at timestamptz not null default now(),
  revision bigint not null default 1 check (revision >= 1),
  primary key (user_id, multiverse)
);

alter table public.game_multiverse_saves enable row level security;

revoke all on table public.game_multiverse_saves from public, anon, authenticated;
grant select, insert, update on table public.game_multiverse_saves to authenticated;

drop policy if exists soe_multiverse_read_own on public.game_multiverse_saves;
create policy soe_multiverse_read_own on public.game_multiverse_saves
  for select to authenticated using ((select auth.uid()) = user_id);

drop policy if exists soe_multiverse_insert_own on public.game_multiverse_saves;
create policy soe_multiverse_insert_own on public.game_multiverse_saves
  for insert to authenticated with check ((select auth.uid()) = user_id);

drop policy if exists soe_multiverse_update_own on public.game_multiverse_saves;
create policy soe_multiverse_update_own on public.game_multiverse_saves
  for update to authenticated using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

commit;
notify pgrst, 'reload schema';
