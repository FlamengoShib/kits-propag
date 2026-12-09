-- PROPAG Entregas versão 0.8.6: senha própria no primeiro acesso
create extension if not exists pgcrypto with schema extensions;

create table if not exists public.usuarios_acesso (
  login            text primary key,
  senha_hash       text not null,
  primeiro_acesso  boolean not null default true,
  senha_trocada_em timestamptz
);
-- Ninguém lê esta tabela pela API: só as funções abaixo
alter table public.usuarios_acesso enable row level security;
revoke all on public.usuarios_acesso from anon, authenticated;

insert into public.usuarios_acesso (login, senha_hash) values
  ('elizeu.silva',      extensions.crypt('123456', extensions.gen_salt('bf'))),
  ('flavio.souza',      extensions.crypt('123456', extensions.gen_salt('bf'))),
  ('ana.austin',        extensions.crypt('123456', extensions.gen_salt('bf'))),
  ('emilena.mantovano', extensions.crypt('123456', extensions.gen_salt('bf')))
on conflict (login) do nothing;

-- Confere usuário e senha; informa se é o primeiro acesso
create or replace function public.login_usuario(p_login text, p_senha text)
returns json language plpgsql security definer set search_path = public, extensions as $$
declare r public.usuarios_acesso;
begin
  select * into r from public.usuarios_acesso where login = lower(trim(p_login));
  if not found or r.senha_hash <> extensions.crypt(p_senha, r.senha_hash) then
    return json_build_object('ok', false);
  end if;
  return json_build_object('ok', true, 'primeiro_acesso', r.primeiro_acesso);
end $$;

-- Conclui o primeiro acesso: troca a senha (se p_nova vier preenchida) e não pergunta mais
create or replace function public.concluir_primeiro_acesso(p_login text, p_senha text, p_nova text)
returns json language plpgsql security definer set search_path = public, extensions as $$
declare r public.usuarios_acesso;
begin
  select * into r from public.usuarios_acesso where login = lower(trim(p_login));
  if not found or r.senha_hash <> extensions.crypt(p_senha, r.senha_hash) then
    return json_build_object('ok', false, 'motivo', 'senha_atual');
  end if;
  if p_nova is not null and length(p_nova) > 0 then
    if length(p_nova) < 6 then return json_build_object('ok', false, 'motivo', 'curta'); end if;
    update public.usuarios_acesso
       set senha_hash = extensions.crypt(p_nova, extensions.gen_salt('bf')), senha_trocada_em = now(), primeiro_acesso = false
     where login = r.login;
    return json_build_object('ok', true, 'trocou', true);
  end if;
  update public.usuarios_acesso set primeiro_acesso = false where login = r.login;
  return json_build_object('ok', true, 'trocou', false);
end $$;

revoke all on function public.login_usuario(text, text) from public;
revoke all on function public.concluir_primeiro_acesso(text, text, text) from public;
grant execute on function public.login_usuario(text, text) to anon, authenticated;
grant execute on function public.concluir_primeiro_acesso(text, text, text) to anon, authenticated;
notify pgrst, 'reload schema';
