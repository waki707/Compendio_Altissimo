-- Compêndio Altíssimo: estado único compartilhado da campanha.
-- Execute este arquivo no SQL Editor do projeto Supabase.
-- Atenção: o acesso anônimo permite que qualquer pessoa que conheça o endpoint
-- público do projeto leia e altere este único estado compartilhado.

create table if not exists public.compendium_state (
  id text primary key check (id = 'main'),
  state jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.compendium_state enable row level security;

revoke all on table public.compendium_state from anon, authenticated;
grant select, insert, update on table public.compendium_state to anon;

drop policy if exists "Public can read shared campaign state" on public.compendium_state;
create policy "Public can read shared campaign state"
  on public.compendium_state for select
  to anon
  using (id = 'main');

drop policy if exists "Public can create shared campaign state" on public.compendium_state;
create policy "Public can create shared campaign state"
  on public.compendium_state for insert
  to anon
  with check (id = 'main');

drop policy if exists "Public can update shared campaign state" on public.compendium_state;
create policy "Public can update shared campaign state"
  on public.compendium_state for update
  to anon
  using (id = 'main')
  with check (id = 'main');

create or replace function public.set_compendium_state_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists compendium_state_updated_at on public.compendium_state;
create trigger compendium_state_updated_at
  before update on public.compendium_state
  for each row execute function public.set_compendium_state_updated_at();
