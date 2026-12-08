-- Kits PROPAG versão 6.7: histórico de ações (somente inclusão e leitura)
create table if not exists public.registros (
  id         bigint generated always as identity primary key,
  criado_em  timestamptz not null default now(),
  usuario    text not null default '',
  categoria  text not null default '',
  acao       text not null,
  turma_id   uuid,
  turma      text not null default '',
  aluno      text not null default '',
  detalhes   text not null default ''
);
create index if not exists registros_criado_idx on public.registros (criado_em desc);

grant select, insert on public.registros to anon, authenticated;
grant usage, select on sequence public.registros_id_seq to anon, authenticated;
alter table public.registros enable row level security;
drop policy if exists "app pode ler registros" on public.registros;
drop policy if exists "app pode registrar" on public.registros;
create policy "app pode ler registros" on public.registros for select to anon, authenticated using (true);
create policy "app pode registrar"     on public.registros for insert to anon, authenticated with check (true);
-- sem update e sem delete: o histórico não pode ser alterado nem apagado pelo app
notify pgrst, 'reload schema';
