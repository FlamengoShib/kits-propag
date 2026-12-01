-- Kits PROPAG: lista de alunos por turma (versão 4.0)

create table if not exists public.alunos (
  id          uuid primary key default gen_random_uuid(),
  turma_id    uuid not null references public.turmas(id) on delete cascade,
  nome        text not null,
  recebido    boolean not null default false,
  recebido_em timestamptz,
  criado_em   timestamptz not null default now(),
  unique (turma_id, nome)
);
create index if not exists alunos_turma_idx on public.alunos (turma_id);

grant select, insert, update, delete on public.alunos to anon, authenticated;
alter table public.alunos enable row level security;
drop policy if exists "app pode ler alunos" on public.alunos;
drop policy if exists "app pode adicionar alunos" on public.alunos;
drop policy if exists "app pode alterar alunos" on public.alunos;
drop policy if exists "app pode remover alunos" on public.alunos;
create policy "app pode ler alunos"       on public.alunos for select to anon, authenticated using (true);
create policy "app pode adicionar alunos" on public.alunos for insert to anon, authenticated with check (true);
create policy "app pode alterar alunos"   on public.alunos for update to anon, authenticated using (true) with check (true);
create policy "app pode remover alunos"   on public.alunos for delete to anon, authenticated using (true);

do $$ begin
  alter publication supabase_realtime add table public.alunos;
exception when duplicate_object then null; end $$;
