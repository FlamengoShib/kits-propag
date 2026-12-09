-- PROPAG Entregas versão 0.8.7: lembrete de senha
alter table public.usuarios_acesso add column if not exists lembrete text;

-- Confere usuário e senha. Se a senha estiver errada e o usuário existir, devolve o lembrete dele
create or replace function public.login_usuario(p_login text, p_senha text)
returns json language plpgsql security definer set search_path = public, extensions as $$
declare r public.usuarios_acesso;
begin
  select * into r from public.usuarios_acesso where login = lower(trim(p_login));
  if not found then return json_build_object('ok', false); end if;
  if r.senha_hash <> extensions.crypt(p_senha, r.senha_hash) then
    return json_build_object('ok', false, 'lembrete', r.lembrete);
  end if;
  return json_build_object('ok', true, 'primeiro_acesso', r.primeiro_acesso);
end $$;

-- Conclui o primeiro acesso: nova senha + lembrete obrigatório, ou mantém 123456
drop function if exists public.concluir_primeiro_acesso(text, text, text);
create or replace function public.concluir_primeiro_acesso(p_login text, p_senha text, p_nova text, p_lembrete text default null)
returns json language plpgsql security definer set search_path = public, extensions as $$
declare r public.usuarios_acesso; l text := nullif(trim(coalesce(p_lembrete, '')), '');
begin
  select * into r from public.usuarios_acesso where login = lower(trim(p_login));
  if not found or r.senha_hash <> extensions.crypt(p_senha, r.senha_hash) then
    return json_build_object('ok', false, 'motivo', 'senha_atual');
  end if;
  if p_nova is not null and length(p_nova) > 0 then
    if length(p_nova) < 6 then return json_build_object('ok', false, 'motivo', 'curta'); end if;
    if l is null then return json_build_object('ok', false, 'motivo', 'sem_lembrete'); end if;
    if length(l) > 80 then return json_build_object('ok', false, 'motivo', 'lembrete_longo'); end if;
    if position(lower(p_nova) in lower(l)) > 0 then return json_build_object('ok', false, 'motivo', 'lembrete_senha'); end if;
    update public.usuarios_acesso
       set senha_hash = extensions.crypt(p_nova, extensions.gen_salt('bf')), senha_trocada_em = now(),
           primeiro_acesso = false, lembrete = l
     where login = r.login;
    return json_build_object('ok', true, 'trocou', true);
  end if;
  update public.usuarios_acesso set primeiro_acesso = false, lembrete = null where login = r.login;
  return json_build_object('ok', true, 'trocou', false);
end $$;

revoke all on function public.concluir_primeiro_acesso(text, text, text, text) from public;
grant execute on function public.concluir_primeiro_acesso(text, text, text, text) to anon, authenticated;

-- Reset geral: todos voltam para 123456 e passam de novo pelo primeiro acesso
update public.usuarios_acesso
   set senha_hash = extensions.crypt('123456', extensions.gen_salt('bf')),
       primeiro_acesso = true, lembrete = null, senha_trocada_em = null;
notify pgrst, 'reload schema';
