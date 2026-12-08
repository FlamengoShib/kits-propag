-- Kits PROPAG versão 6.6: quem fez cada entrega
alter table public.alunos
  add column if not exists camisa_por   text,
  add column if not exists material_por text;
notify pgrst, 'reload schema';
