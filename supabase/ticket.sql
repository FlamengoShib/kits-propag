-- Kits PROPAG versão 7.1: entrega do ticket refeição (item separado do kit)
alter table public.alunos
  add column if not exists ticket    boolean not null default false,
  add column if not exists ticket_em timestamptz;
notify pgrst, 'reload schema';
