---
name: design-de-entrega
description: Design de entrega. Aplica o sistema visual do PROPAG Entregas (versão 1.0.3) em qualquer arquivo HTML. Inclui cores claro/escuro, uma cor fixa por item, cartões indicadores com anel de porcentagem, degradê diagonal que enche e reflexo passando, cartão de destaque, painel de filtros, fila com folha de calendário, cartão de turma, barras de 0 a 100% por categoria, lista de atenção, fichas de entrega por pessoa e botão de voltar ao topo. Use quando o usuário pedir "o design de entrega", "o visual do PROPAG", "os cartões com anel", "o mesmo design do app de entregas" ou quiser montar painel, dashboard ou controle de entregas com esse visual. Para o cabeçalho, use junto a skill cabecalho-de-entrega.
---

# Design de Entrega

Reproduz o visual do PROPAG Entregas em outros sistemas, com os mesmos componentes, cores e efeitos.

## Arquivos

- `assets/design-entrega.css`: tokens e todos os componentes. Todas as classes têm o prefixo `de-`, para não colidir com o arquivo de destino. É a fonte da verdade: copie dele, não reescreva de memória.
- `assets/design-entrega.js`: ajudantes `DE.*` (siglas, iniciais, cores, porcentagens, filtro por cartões e botão de topo). Não usa bibliotecas.
- `assets/exemplo.html`: página com todos os componentes funcionando e dados fictícios. Copie o HTML de cada componente daqui.

## Componentes

| Componente | Classe | Para quê |
|---|---|---|
| Cartão indicador | `.de-ind` + `data-cor` + `data-p` | Número, anel com %, barra, degradê que enche e reflexo. Com `role="button"`, vira filtro |
| Destaque | `.de-ind.destaque` em `.de-grade-ind.com-destaque` | Meta principal com anel grande |
| Anel | `.de-anel` (`.p` pequeno, `.g` grande) | Porcentagem dentro; brilho que respira |
| Variação | `.de-delta` | "↑ 18 em 7 dias" |
| Filtros | `.de-filtros`, `.de-busca`, `.de-chip` | Busca, seletores e chips com contador `<b>` |
| Fila por data | `.de-dia` + `.de-folha` (`.atrasada`, `.breve`) | Folha de calendário ligada por linha pontilhada |
| Cartão de turma | `.de-turma[data-st]` | Topo com sigla e status, etiquetas, 3 quadros com anel, faixa do kit, seletor de status e rodapé |
| Seletor de status | `.de-seg` | Aguardando / Parcial / Entregue, com indicador deslizante |
| Barras por categoria | `.de-cr` + `.de-cr-bar` | Barras de 0 a 100%; `.pior` destaca a mais atrasada |
| Lista de atenção | `.de-at` + `.de-mt` | Linha por item pendente, com medidores coloridos e "faltam" |
| Fichas por pessoa | `.de-pessoa` + `.de-ficha[aria-pressed]` | Entregue = colorida com data; pendente = tracejada |
| Voltar ao topo | `.de-topo` (criado por `DE.topo()`) | Aparece depois de 700px, ou com filtro ativo depois de 150px |

**Cores por papel (`data-cor`):** `azul` (todos/geral), `bad` (aguardando/atrasado), `parc` (parcial), `ok` (entregue/completo), `cam` (camisas, azul), `mat` (material, laranja) e `tic` (ticket, verde-água).

## Entradas

Pergunte só o que não der para deduzir do arquivo de destino ou do pedido:
1. Quais componentes usar. Padrão: os que o pedido citar.
2. Os itens controlados e suas cores. Padrão: camisas, material e ticket. Para outros itens, reaproveite `cam`, `mat` e `tic` na ordem e diga isso ao usuário.
3. De onde vêm os números: fixos no HTML, calculados no JS ou de um banco de dados.

## Fluxo de trabalho

1. **Ler o arquivo de destino.** Veja tokens existentes (`--azul`, `--ok`…), fontes, tema escuro e classes `de-` já usadas.
2. **Trazer o CSS.**
   - Em app de arquivo único: cole `design-entrega.css` dentro do `<style>`.
   - Em projeto com pastas: copie o arquivo e faça o `<link>`.
   - Se o destino já tiver tokens com outros valores, pergunte qual manter.
3. **Trazer as fontes:** Barlow Semi Condensed (500/600/700) e DM Sans (400–700) do Google Fonts, se faltarem.
4. **Montar o HTML** copiando os blocos de `exemplo.html`. Cada cartão com porcentagem precisa de:
   - `data-p` (0 a 100);
   - `<span class="de-enche">` para o degradê;
   - `<span class="de-anel"><b></b></span>` para o anel.
5. **Trazer o JS** (`design-entrega.js`) e chamar `DE.iniciar()` depois de montar a página. Quando um número mudar, chame `DE.definir(elemento, porcentagem)`: o anel, a barra e o degradê andam suavemente até o novo valor.
6. **Filtros:** use `DE.filtroPorCartoes(grade, aoMudar)` nos cartões clicáveis, com `data-filtro` em cada um. O primeiro cartão é "Todos".
7. **Topo:** chame `const atualizar = DE.topo(() => filtroAtivo)` e chame `atualizar()` quando o filtro mudar.
8. **Validar** (abaixo) e mostrar capturas no claro, no escuro e no celular.

## Regras (aprendidas no PROPAG)

- **Uma cor por item em todo lugar:** cartão, anel, barra, ficha, medidor e legenda. Nunca troque a cor de um item entre gráficos.
- **Degradê:** sempre diagonal (135°), saindo do canto superior esquerdo, sem linha de borda. A ponta fica em `p × 1,95%`: 36% chega a cerca de 70% do cartão, e 100% cobre o cartão inteiro.
- **Seletores de status (`.de-seg`):** o `name` dos rádios deve ser único por cópia do cartão. Se o mesmo item aparecer em duas listas, use, por exemplo, `st_fila_ID` e `st_entregues_ID`. Nomes repetidos fazem o seletor mostrar o status errado.
- **Nada de nomes genéricos novos:** classes sem prefixo (como `.kit`) colidem com o projeto de destino. Crie variações sempre com `de-`.
- **Números calculados na hora de mostrar:** nunca guarde um total na primeira renderização. Se os dados chegarem depois, o número fica errado, como aconteceu com o "0 turmas" na rosca do PROPAG.
- **Movimento:** reflexo, brilho da barra e anel que respira ficam escalonados entre os cartões. Tudo desliga com `prefers-reduced-motion`, inclusive os pseudo-elementos.
- **Texto:** em português brasileiro, frases curtas, unidades no singular quando for 1 ("1 turma entregue"). Texto vindo do usuário entra com `textContent`.
- **Página:** quem usar `DE.topo()` deve deixar `class="de-espaco-topo"` no conteúdo principal, para o botão não cobrir o último item.
- **Cartão "Todos":** não use 100% no anel, porque o degradê cobriria o cartão inteiro sem dizer nada. Use a parte concluída, como no PROPAG ("13% concluído").
- **JS colado na página:** nunca escreva a tag de fechamento de script, nem dentro de comentário. Ela encerra o script antes da hora.
- Não alterar nada fora dos componentes pedidos.

## Validação

O resultado só está pronto quando:
- não há erro no console;
- cada anel mostra o número certo, e o degradê cresce de acordo (0% = nada, 100% = cartão todo colorido);
- em 1366px os cartões indicadores ficam 4 por linha; em 390px ficam 2 por linha, o destaque ocupa a largura toda e não há rolagem para o lado;
- o tema escuro funciona automático e com `data-theme="dark"`;
- os cartões clicáveis marcam um só ativo e voltam para "Todos" no segundo clique;
- o botão de topo aparece e some nas condições descritas e sobe a página.

Com navegador (Playwright), tire capturas em 1366×900 (claro e escuro) e 390×844 e confira.

## Exemplos de pedidos

1. "Usa o design de entrega no `almoxarifado.html`: 4 cartões de status (Pendente, Separado, Retirado, Todos) clicáveis como filtro."
2. "Monta um dashboard de entrega de uniformes com o destaque de kit completo, os cartões por item e as barras por curso."
3. "Coloca a lista de atenção e o botão de voltar ao topo na minha página de turmas."

## Casos-limite

- **Total zero:** porcentagem 0, anel vazio, sem degradê, e um texto como "Nenhum aluno importado".
- **Mais de 3 itens:** reaproveite as cores na ordem e avise. Não invente uma quarta cor sem perguntar.
- **Navegador sem `@property`:** anel e degradê aparecem direto no valor final, sem animação. É aceitável.
- **Arquivo que não é HTML:** avise e não altere.
