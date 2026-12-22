-- Caixa mensal: banco de dados da conta na nuvem.
-- Cole este arquivo inteiro no SQL Editor do Supabase e clique em Run.
-- Pode rodar de novo sem problema: ele não apaga dados.

-- Lançamentos (um por linha). O conteúdo fica em "data".
create table if not exists public.tx (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null default auth.uid() references auth.users(id) on delete cascade,
  data        jsonb not null,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  constraint tx_data_size check (octet_length(data::text) <= 4000)
);
create index if not exists tx_user_created_idx on public.tx (user_id, created_at);

-- Configurações (uma linha por pessoa): limites, categorias, metas e investimentos.
create table if not exists public.settings (
  user_id     uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  data        jsonb not null default '{}'::jsonb,
  updated_at  timestamptz not null default now(),
  constraint settings_data_size check (octet_length(data::text) <= 200000)
);

alter table public.tx enable row level security;
alter table public.settings enable row level security;

-- Ponto único para, no futuro, deixar a sincronização só para assinantes.
-- Hoje toda pessoa com conta pode sincronizar.
create or replace function public.can_sync(uid uuid)
returns boolean
language sql
stable
as $$ select uid is not null $$;

-- Cada pessoa só enxerga e altera as próprias linhas.
drop policy if exists tx_select_own on public.tx;
drop policy if exists tx_insert_own on public.tx;
drop policy if exists tx_update_own on public.tx;
drop policy if exists tx_delete_own on public.tx;
create policy tx_select_own on public.tx for select to authenticated
  using (user_id = auth.uid());
create policy tx_insert_own on public.tx for insert to authenticated
  with check (user_id = auth.uid() and public.can_sync(auth.uid()));
create policy tx_update_own on public.tx for update to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid() and public.can_sync(auth.uid()));
create policy tx_delete_own on public.tx for delete to authenticated
  using (user_id = auth.uid());

drop policy if exists settings_select_own on public.settings;
drop policy if exists settings_insert_own on public.settings;
drop policy if exists settings_update_own on public.settings;
drop policy if exists settings_delete_own on public.settings;
create policy settings_select_own on public.settings for select to authenticated
  using (user_id = auth.uid());
create policy settings_insert_own on public.settings for insert to authenticated
  with check (user_id = auth.uid() and public.can_sync(auth.uid()));
create policy settings_update_own on public.settings for update to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid() and public.can_sync(auth.uid()));
create policy settings_delete_own on public.settings for delete to authenticated
  using (user_id = auth.uid());

-- Quem não entrou na conta não acessa nada.
revoke all on public.tx from anon;
revoke all on public.settings from anon;

-- Atualiza "updated_at" sozinho a cada alteração.
create or replace function public.touch_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;
drop trigger if exists tx_touch on public.tx;
create trigger tx_touch before update on public.tx
  for each row execute function public.touch_updated_at();
drop trigger if exists settings_touch on public.settings;
create trigger settings_touch before update on public.settings
  for each row execute function public.touch_updated_at();

-- Avisa os outros aparelhos na hora em que algo muda.
do $$
begin
  alter publication supabase_realtime add table public.tx;
exception when duplicate_object then null;
end $$;
do $$
begin
  alter publication supabase_realtime add table public.settings;
exception when duplicate_object then null;
end $$;

-- "Excluir conta" no app: a pessoa logada apaga o próprio usuário.
-- Os lançamentos e as configurações são apagados junto (on delete cascade).
create or replace function public.delete_account()
returns void
language sql
security definer
set search_path = ''
as $$ delete from auth.users where id = auth.uid(); $$;
revoke all on function public.delete_account() from public, anon;
grant execute on function public.delete_account() to authenticated;
