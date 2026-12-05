-- Kits PROPAG versão 6.3: número de vagas de cada turma
alter table public.turmas add column if not exists vagas integer;
notify pgrst, 'reload schema';
