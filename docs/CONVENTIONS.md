# Convenções

> Documento vivo. Registra os padrões que o código já segue e os que valem daqui para frente.
> Última revisão: 2026-12-13.

## Idioma

- **Código** (identificadores, comentários): inglês. Ex.: `spawn`, `towerFits`, `nextRaid`.
- **Texto para o jogador** (dicas, rótulos, `aria-label`, `title`, nomes em `names`): português do Brasil.
- **Documentação, descrições de PR e changelog**: português do Brasil.
- **Títulos de commit**: inglês, no imperativo, com o número do PR no final quando vier de merge (`Add animated swordsman art (#5)`). Os títulos dos PRs têm sido em português.

## Estilo de código (como está hoje)

- JavaScript moderno (ES2022), módulo ES, com ponto e vírgula.
- Indentação de 2 espaços, aspas simples, arrow functions curtas.
- Funções e métodos em `camelCase`; constantes de mundo em `UPPER_SNAKE_CASE` (`WIDTH`, `BRIDGE`); tabelas de dados em `camelCase` (`cards`, `stats`).
- Entidades são objetos simples com o campo `kind`; não há classes por tipo de unidade. Ao criar um tipo novo, adicione-o em `stats`, `names`, nas checagens `isUnit` ou `isResource` e em `texture`.
- Nada de lógica de jogo no `index.html` ou no `style.css`. O CSS só cuida de layout e da apresentação do canvas.

## Dados de balanceamento

- Custos ficam em `cards`, vida e raio em `stats`, nomes em `names`. Novos números de balanceamento devem ir para tabelas como essas, não para literais dentro de métodos.
- Ao mudar um custo, atualize também o `aria-label` e o `title` do botão correspondente em `index.html` e o documento do domínio em `docs/domains/`.

## Interface e acessibilidade

- Todo botão tem `aria-label` e `title` em português; ícones usam `alt=""`.
- Informação importante para quem joga precisa estar visível na tela, não só para leitor de tela. O bloco `.visually-hidden` pode continuar existindo para leitores de tela, mas não deve ser o único lugar de uma informação (ver dívida 1 em [CURRENT_STATE.md](CURRENT_STATE.md)).
- Toda ação de teclado tem um equivalente por toque ou clique.

## Assets

As regras abaixo valem para a arte do protótipo Phaser. A direção de arte do mundo novo (cartoon 3D estilizado) está na [ADR 0002](adr/0002-migracao-para-godot-e-mundo-grande.md); as convenções de assets da versão Godot entram aqui junto com a migração.

- PNG RGBA, desenhados para `nearest-neighbor` (`pixelArt: true` e `image-rendering: pixelated`).
- Folhas de sprite animadas: quadros de 64 × 64 px em uma linha, alinhados pelo ponto de apoio dos pés, um arquivo por estado (`idle.png`, `walk.png`, ...), em uma pasta por personagem (`assets/lenhador/`, `assets/guerreiro/`).
- Arte de recursos em `assets/recursos/`, com um arquivo por estado (`birch`, `birch-fallen`, `birch-stump`).
- Toda arte que vem de fora (Drive) tem a origem registrada no README e em [domains/arte-e-assets.md](domains/arte-e-assets.md).
- Arte original gerada por código fica em `assets/draw.py`.

## Commits, branches e PRs

- Trabalho em branch própria, integrado por PR com merge em `main`.
- Descrição do PR em português com o que muda e como foi verificado (ex.: `node --check game.js`, teste manual no Chromium).
- Todo PR que mude comportamento atualiza `docs/CURRENT_STATE.md`, `docs/CHANGELOG.md` e, quando couber, `docs/NEXT_STEPS.md` e o domínio afetado.
- Decisões de arquitetura viram ADR em `docs/adr/` e uma linha em `docs/DECISIONS.md`.

## Documentação viva

- Antes de mudar código, leia `README.md`, `docs/PROJECT_CONTEXT.md`, `docs/CURRENT_STATE.md`, `docs/ARCHITECTURE.md`, `docs/CONVENTIONS.md`, `docs/NEXT_STEPS.md` e o domínio afetado.
- O código é a fonte de verdade dos números. Os documentos descrevem as regras e apontam para onde elas vivem no código.
- Cada documento traz no topo a data e o commit da última revisão.
