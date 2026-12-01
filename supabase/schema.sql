-- CRM Comercial: estrutura do banco (Supabase). Rode uma vez no SQL Editor do projeto.
create table if not exists public.crm_state (id text primary key, data jsonb not null default '{}'::jsonb, updated_at timestamptz not null default now());
create table if not exists public.crm_users (email text primary key, nome text not null, senha text not null, funcao text not null default 'SDR', tel text default '', created_at timestamptz not null default now());
create table if not exists public.crm_inbox (id bigserial primary key, ref text not null unique, tipo text not null, dados jsonb not null default '{}'::jsonb, criado timestamptz not null default now(), processado boolean not null default false, processado_em timestamptz);
create table if not exists public.crm_config (chave text primary key, valor text not null);

-- login: o app manda o header x-crm-key = "email:senha"
create or replace function public.crm_me() returns table(email text, funcao text) language sql stable security definer set search_path to 'public' as $$
  select lower(u.email), u.funcao from public.crm_users u
  where lower(u.email) || ':' || u.senha = (current_setting('request.headers', true)::json ->> 'x-crm-key') limit 1; $$;
create or replace function public.crm_valid() returns boolean language sql stable security definer set search_path to 'public' as $$ select exists (select 1 from public.crm_me()); $$;
create or replace function public.crm_admin() returns boolean language sql stable security definer set search_path to 'public' as $$ select exists (select 1 from public.crm_me() m where m.funcao = 'Admin'); $$;

-- entrada de leads/vendas por webhook (formulário, checkout). Chave guardada como sha256 em crm_config.inbox_key_sha256
create or replace function public.crm_inbox_add(p_key text, p_ref text, p_tipo text, p_dados jsonb) returns boolean language plpgsql security definer set search_path to 'public' as $$
begin
  if p_key is null or encode(sha256(convert_to(p_key, 'UTF8')), 'hex') is distinct from (select valor from public.crm_config where chave = 'inbox_key_sha256') then
    raise exception 'acesso negado' using errcode = '42501';
  end if;
  if p_tipo not in ('lead', 'venda', 'reembolso') or length(p_ref) > 200 then raise exception 'evento inválido'; end if;
  insert into public.crm_inbox (ref, tipo, dados) values (p_ref, p_tipo, p_dados) on conflict (ref) do nothing;
  return true;
end $$;

alter table public.crm_state enable row level security;
alter table public.crm_users enable row level security;
alter table public.crm_inbox enable row level security;
alter table public.crm_config enable row level security;
create policy crm_state_select on public.crm_state for select using (crm_valid());
create policy crm_state_insert on public.crm_state for insert with check (crm_valid());
create policy crm_state_update on public.crm_state for update using (crm_valid()) with check (crm_valid());
create policy crm_users_select on public.crm_users for select using (crm_admin() or lower(email) = (select m.email from crm_me() m));
create policy crm_users_insert on public.crm_users for insert with check (crm_admin());
create policy crm_users_update on public.crm_users for update using (crm_admin()) with check (crm_admin());
create policy crm_users_delete on public.crm_users for delete using (crm_admin());
create policy crm_inbox_select on public.crm_inbox for select using (crm_valid());
create policy crm_inbox_update on public.crm_inbox for update using (crm_valid()) with check (crm_valid());

-- primeiro acesso (troque e-mail e senha)
insert into public.crm_users (email, nome, senha, funcao) values ('admin@empresa.com', 'Admin', 'troque-esta-senha', 'Admin') on conflict do nothing;
