# Kits PROPAG

Controle de entrega dos kits PROPAG por turma, com lista de alunos.

- **App:** https://kits-propag.vercel.app
- **Banco de dados:** Supabase (projeto `kits-propag`)

## Como funciona
- As turmas aparecem em ordem de prioridade pela data de início.
- Cada card tem o status do kit: **Aguardando**, **Parcial** ou **Entregue**.
- Em **Alunos**, importe o PDF com a lista da turma, revise os nomes e marque quem recebeu.
  O status da turma muda sozinho conforme os alunos são marcados.

## Arquivos
- `index.html`: o app inteiro (HTML, CSS e JavaScript).
- `supabase/schema.sql`: tabela de turmas e regras de acesso.
- `supabase/alunos.sql`: tabela de alunos (versão 4.0).

## Publicação
Cada envio para a branch `main` publica automaticamente no Vercel.
