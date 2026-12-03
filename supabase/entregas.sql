-- Kits PROPAG versão 5.0: entrega separada de Camisa e Material didático por aluno
-- Rode uma vez no SQL Editor do Supabase.

alter table public.alunos
  add column if not exists camisa      boolean not null default false,
  add column if not exists camisa_em   timestamptz,
  add column if not exists material    boolean not null default false,
  add column if not exists material_em timestamptz;

-- Quem já estava marcado como "recebeu" passa a ter os dois itens entregues
update public.alunos
   set camisa = true,  camisa_em = coalesce(recebido_em, now()),
       material = true, material_em = coalesce(recebido_em, now())
 where recebido and not camisa and not material;

-- Faz a API do Supabase enxergar as colunas novas na hora
notify pgrst, 'reload schema';
