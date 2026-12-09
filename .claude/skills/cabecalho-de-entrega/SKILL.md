---
name: cabecalho-de-entrega
description: Cabeçalho de entrega. Aplica o cabeçalho padrão do PROPAG Entregas (faixa azul SENAC com logo, nome do sistema com destaque em laranja, subtítulo, versão clicável, abas, indicador de conexão e chip do usuário com Histórico e Sair, com brilho animado e tema claro/escuro) em qualquer arquivo HTML. Use quando o usuário pedir "o cabeçalho de entrega", "o cabeçalho do PROPAG", "o mesmo topo/header do app de entregas", "a faixa azul do Senac" ou quiser padronizar o topo de outro sistema SENAC.
---

# Cabeçalho de Entrega

Reproduz fielmente o cabeçalho do app PROPAG Entregas em outro arquivo HTML, mudando só textos, abas e ações.

## Arquivos

- `assets/cabecalho.html`: modelo completo e funcional (CSS, HTML e JS). É a fonte da verdade: copie dele, não reescreva de memória.
- `assets/logo-senac.png`: logo Senac (160×96). Em app de arquivo único, embuta como `data:image/png;base64,...`; em projeto com pastas, copie o arquivo e use o caminho relativo.

## Entradas

Pergunte só o que não for possível deduzir do arquivo de destino. Valores padrão entre parênteses.

| Marcador | O que é | Exemplo |
|---|---|---|
| `{{SISTEMA}}` | Primeira palavra, branca e em negrito | PROPAG |
| `{{DESTAQUE}}` | Segunda parte, em laranja | Entregas |
| `{{SUBTITULO}}` | Linha pequena abaixo | Camisas · Materiais · Ticket |
| `{{VERSAO}}` | Número no formato 0.x.y (0.1.0) | 0.1.0 |
| `{{ABA_1}}`, `{{ABA_2}}` | Abas (pode ter 0 a 4) | Entregas, Dashboard |
| `{{STATUS}}` | Texto do chip de conexão | Conectado |
| `{{LOGO_SRC}}` | Logo (logo-senac.png) | data:image/png;base64,... |
| `{{USUARIO_EXEMPLO}}` | Só para o exemplo | Ana Austin |

## Fluxo de trabalho

1. **Ler o arquivo de destino.** Veja se já existe `<header>`, variáveis CSS em `:root`, fontes e nomes de classe que possam colidir (`.topnav`, `.brand`, `.nav-tab`, `.user-chip`, `.live`, `.gutter`, `.spacer`).
2. **Arquivo novo:** copie `assets/cabecalho.html` inteiro, troque os marcadores e apague o bloco "Conteúdo de exemplo".
3. **Arquivo existente:** copie apenas:
   - o `<link>` das fontes Barlow Semi Condensed + DM Sans (se faltar);
   - os tokens `:root` (só as variáveis que faltarem; se o arquivo já tiver `--azul`, `--laranja` etc. com outros valores, pergunte qual manter);
   - o CSS entre "CABEÇALHO PROPAG: faixa azul" e o `@media (prefers-reduced-motion...)`;
   - o HTML entre `<!-- CABEÇALHO PROPAG (início) -->` e `(fim)`, logo após `<body>`, substituindo o cabeçalho antigo se o usuário pedir;
   - o objeto `Cabecalho` do `<script>`, ligando `usuario()`, `status()` e `abas()` aos dados reais.
4. **Colisões de nome:** se alguma classe já existir com outro significado, prefixe todas as classes do cabeçalho com `cab-` de forma consistente (CSS, HTML e JS).
5. **Ajustes opcionais**, só se pedidos:
   - remover abas: apague o `<nav class="nav-tabs">` inteiro;
   - remover chip de conexão ou de usuário: apague o `div` correspondente;
   - sem login: remova os botões Histórico/Sair, mantendo o resto.
6. **Ações:** ligue `#btn-versoes`, `#btn-hist` e `#btn-sair` às funções do sistema. Nunca deixe os `alert()` do exemplo no resultado final.
7. **Validar** (abaixo) e mostrar o resultado.

## Regras

- Obrigatório manter: gradiente `--nav-a → --nav-b`, logo em placa branca com brilho, nome com destaque `#FFB04D`, linha laranja na aba ativa, os dois brilhos (`faixaBrilho` e `lgBrilho`, 12 s em loop) e o respeito a `prefers-reduced-motion`.
- Obrigatório manter tema claro e escuro (os três blocos de tokens).
- Não usar bibliotecas; só HTML, CSS e JS puros.
- Textos de interface em português brasileiro.
- Não alterar nada fora do cabeçalho no arquivo de destino, exceto acrescentar fontes e tokens que faltarem.
- Texto vindo do usuário entra com `textContent`, nunca `innerHTML`.

## Validação

O resultado só está pronto quando:
- nenhum `{{...}}` sobrou no arquivo (`grep -n '{{' arquivo.html` vazio);
- não há erros no console ao abrir a página;
- a 1366 px tudo cabe em uma linha; a 390 px as abas ocupam a largura toda embaixo e não há rolagem horizontal;
- no tema escuro a faixa fica azul-petróleo (`#0C2B40 → #081C2A`);
- clicar numa aba muda o sublinhado laranja e a URL (`#view`).

Se houver navegador (Playwright), tire capturas em 1366×820 e 390×844 e confira.

## Exemplos de pedidos

1. "Coloca o cabeçalho do PROPAG no `almoxarifado.html`, com o nome SENAC Almoxarifado e as abas Estoque e Pedidos."
2. "Cria uma página nova `relatorios.html` com o cabeçalho PROPAG, sem abas, versão 0.1.0."
3. "Usa o topo do app de entregas aqui, mas sem o chip de usuário."

## Casos-limite

- **Arquivo sem `<body>` ou que não é HTML:** avise e não altere.
- **Nome muito longo:** mantenha; no celular o texto quebra sozinho. Sugira encurtar o subtítulo se passar de ~40 caracteres.
- **Mais de 4 abas:** avise que no celular ficam apertadas e sugira um menu.
