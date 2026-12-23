-- Caixa mensal: metas em conjunto (recurso Pro).
-- Rode depois de setup.sql. Pode rodar de novo sem problema.

create table if not exists public.metas (
  id         uuid primary key default gen_random_uuid(),
  titulo     text not null check (length(trim(titulo)) > 0),
  valor_alvo numeric(12,2) not null check (valor_alvo > 0),
  prazo      date,
  criador_id uuid not null references auth.users(id) on delete cascade
);
create table if not exists public.meta_participantes (
  meta_id    uuid not null references public.metas(id) on delete cascade,
  usuario_id uuid not null references auth.users(id) on delete cascade,
  status     text not null default 'ativo' check (status in ('pendente','ativo','recusou')),
  primary key (meta_id, usuario_id)
);
create table if not exists public.meta_contribuicoes (
  id         uuid primary key default gen_random_uuid(),
  meta_id    uuid not null references public.metas(id) on delete cascade,
  usuario_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  valor      numeric(12,2) not null check (valor > 0),
  criado_em  timestamptz not null default now()
);
-- Convite guardado pelo e-mail: quem convida não descobre se o e-mail tem conta.
create table if not exists public.meta_convites (
  meta_id uuid primary key references public.metas(id) on delete cascade,
  email   text not null
);

create or replace function public.status_na_meta(p_meta uuid) returns text
language sql stable security definer set search_path = '' as $$
  select status from public.meta_participantes
  where meta_id = p_meta and usuario_id = auth.uid()
$$;

-- E-mail confirmado de quem está logado
create or replace function public.meu_email() returns text
language sql stable security definer set search_path = '' as $$
  select lower(email) from auth.users
  where id = auth.uid() and email_confirmed_at is not null
$$;

-- Quem tem Pro. Só o dono do projeto edita (Table Editor ou SQL Editor).
-- "ate" vazio = sem data para acabar.
create table if not exists public.pro_liberados (
  email      text primary key,
  ate        date,
  observacao text
);
alter table public.pro_liberados enable row level security;  -- sem políticas: o app não lê nem grava
revoke all on public.pro_liberados from anon, authenticated;

create or replace function public.eh_pro() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.pro_liberados
                 where lower(trim(email)) = public.meu_email()
                   and (ate is null or ate >= current_date))
$$;

create or replace function public.criar_meta(p_titulo text, p_valor numeric, p_prazo date default null)
returns uuid language plpgsql security definer set search_path = '' as $$
declare v_id uuid;
begin
  if auth.uid() is null then raise exception 'Faça login'; end if;
  if not public.eh_pro() then raise exception 'Metas em conjunto fazem parte do plano Pro'; end if;
  insert into public.metas (titulo, valor_alvo, prazo, criador_id)
  values (p_titulo, p_valor, p_prazo, auth.uid()) returning id into v_id;
  insert into public.meta_participantes (meta_id, usuario_id, status) values (v_id, auth.uid(), 'ativo');
  return v_id;
end $$;

create or replace function public.convidar(p_meta uuid, p_email text)
returns void language plpgsql security definer set search_path = '' as $$
declare v_email text := lower(trim(p_email));
begin
  perform 1 from public.metas where id = p_meta and criador_id = auth.uid() for update;
  if not found then raise exception 'Só o criador pode convidar'; end if;
  if not public.eh_pro() then raise exception 'Metas em conjunto fazem parte do plano Pro'; end if;
  if exists (select 1 from public.meta_participantes where meta_id = p_meta and usuario_id <> auth.uid() and status = 'ativo') then
    raise exception 'Esta meta já tem um parceiro';
  end if;
  if v_email = public.meu_email() then raise exception 'Use o e-mail da outra pessoa'; end if;
  insert into public.meta_convites (meta_id, email) values (p_meta, v_email)
  on conflict (meta_id) do update set email = excluded.email;
end $$;

create or replace function public.responder_convite(p_meta uuid, p_aceitar boolean)
returns void language plpgsql security definer set search_path = '' as $$
begin
  delete from public.meta_convites where meta_id = p_meta and email = public.meu_email();
  if not found then raise exception 'Convite não encontrado'; end if;
  if p_aceitar then
    insert into public.meta_participantes (meta_id, usuario_id, status) values (p_meta, auth.uid(), 'ativo')
    on conflict (meta_id, usuario_id) do update set status = 'ativo';
  end if;
end $$;

-- Tudo que a tela precisa: minhas metas em conjunto e convites recebidos
drop function if exists public.minhas_metas_conjuntas();
create function public.minhas_metas_conjuntas()
returns table (id uuid, titulo text, valor_alvo numeric, prazo date, convite boolean,
               sou_criador boolean, parceiro text, convidado text, total numeric, minha_parte numeric)
language sql stable security definer set search_path = '' as $$
  select m.id, m.titulo, m.valor_alvo, m.prazo, false, m.criador_id = auth.uid(),
    (select u.email::text from public.meta_participantes p join auth.users u on u.id = p.usuario_id
      where p.meta_id = m.id and p.usuario_id <> auth.uid() and p.status = 'ativo' limit 1),
    (select c.email from public.meta_convites c where c.meta_id = m.id and m.criador_id = auth.uid()),
    (select coalesce(sum(valor), 0) from public.meta_contribuicoes where meta_id = m.id),
    (select coalesce(sum(valor), 0) from public.meta_contribuicoes where meta_id = m.id and usuario_id = auth.uid())
  from public.metas m
  where public.status_na_meta(m.id) = 'ativo'
  union all
  select m.id, m.titulo, m.valor_alvo, m.prazo, true, false,
    (select u.email::text from auth.users u where u.id = m.criador_id), null, 0, 0
  from public.meta_convites c join public.metas m on m.id = c.meta_id
  where c.email = public.meu_email()
$$;

drop view if exists public.meta_progresso;

alter table public.metas enable row level security;
alter table public.meta_participantes enable row level security;
alter table public.meta_contribuicoes enable row level security;
alter table public.meta_convites enable row level security;  -- sem políticas: só as funções acessam

drop policy if exists ver_meta on public.metas;
drop policy if exists excluir_meta on public.metas;
drop policy if exists ver_participantes on public.meta_participantes;
drop policy if exists ver_contribuicoes on public.meta_contribuicoes;
drop policy if exists contribuir on public.meta_contribuicoes;
drop policy if exists desfazer on public.meta_contribuicoes;
create policy ver_meta on public.metas for select to authenticated
  using (public.status_na_meta(id) = 'ativo');
create policy excluir_meta on public.metas for delete to authenticated
  using (criador_id = auth.uid());
create policy ver_participantes on public.meta_participantes for select to authenticated
  using (public.status_na_meta(meta_id) = 'ativo');
create policy ver_contribuicoes on public.meta_contribuicoes for select to authenticated
  using (public.status_na_meta(meta_id) = 'ativo');
create policy contribuir on public.meta_contribuicoes for insert to authenticated
  with check (usuario_id = auth.uid() and public.status_na_meta(meta_id) = 'ativo');
create policy desfazer on public.meta_contribuicoes for delete to authenticated
  using (usuario_id = auth.uid() and public.status_na_meta(meta_id) = 'ativo');

revoke all on public.metas, public.meta_participantes, public.meta_contribuicoes, public.meta_convites from anon, authenticated;
grant select, delete on public.metas to authenticated;
grant select on public.meta_participantes to authenticated;
grant select, insert, delete on public.meta_contribuicoes to authenticated;
revoke execute on function public.status_na_meta, public.eh_pro, public.meu_email, public.criar_meta,
  public.convidar, public.responder_convite, public.minhas_metas_conjuntas from public, anon, authenticated;
grant execute on function public.eh_pro, public.status_na_meta, public.criar_meta, public.convidar,
  public.responder_convite, public.minhas_metas_conjuntas to authenticated;
