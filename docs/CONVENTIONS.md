# Convenções

> Documento vivo. Registra os padrões que o código segue e os que valem daqui para frente.
> Última revisão: 2026-12-14, no PR da praça do posto no celular, sobre o commit `77c91b2`.

## Idioma

- **Código** (identificadores, comentários): inglês. Ex.: `spawn_unit`, `tower_fits`, `next_raid`.
- **Texto para o jogador** (avisos, rótulos, nomes em `Rules.UNITS`): português do Brasil.
- **Documentação, descrições de PR e changelog**: português do Brasil.
- **Títulos de commit**: inglês, no imperativo. Os títulos dos PRs têm sido em português.

## GDScript

- Godot 4.8, GDScript com **tipos explícitos**. O 4.8 recusa `var x := dict.valor` (inferência a partir de `Variant`); escreva `var x: float = dict.valor`.
- Indentação com tabulação (padrão do Godot). Funções e variáveis em `snake_case`, classes em `PascalCase` com `class_name`, constantes em `UPPER_SNAKE_CASE`.
- Um script por responsabilidade (ver [ARCHITECTURE.md](ARCHITECTURE.md)). A simulação (`Match`, `WorldMap`) não lê entrada nem desenha HUD; ela emite sinais.
- Funções e membros privados começam com `_`.
- Entidades são uma classe só (`Entity`) com o campo `kind`; o que muda por tipo vem de `Rules.UNITS` ou `Rules.BUILDINGS`.

## Dados de balanceamento

- Todo número de jogo (custo, vida, dano, alcance, velocidade, tempos, tamanho do mapa) fica em `scripts/rules.gd`.
- Valores vindos do Phaser trazem o comentário `Phaser`; os novos são documentados na página do domínio.
- Ao mudar um número, atualize a página do domínio em `docs/domains/` no mesmo PR. O texto da carta no HUD lê custo e atalho de `Rules`, então não precisa de ajuste manual.

## Interface

- Informação importante para quem joga fica visível na tela (recursos, avisos, seleção, fim de partida).
- Toda ação de teclado tem equivalente por clique ou toque (cartas do HUD, botões de pausa e tela cheia, minimapa).
- Textos curtos, frases inteiras, em português.

## Arte

- Direção: cartoon estilizado (pedido em 3D na ADR 0002, hoje pintado em 2D isométrico pela [ADR 0004](adr/0004-visual-2d-isometrico.md) e pela [ADR 0007](adr/0007-cena-2d-isometrica.md)), proporções de brinquedo de vinil, silhuetas exageradas, cantos chanfrados, gradientes, contorno limpo, paleta vibrante, leitura clara de cima ([ADR 0002](adr/0002-migracao-para-godot-e-mundo-grande.md)).
- Cenário, posto e unidades são sprites pintados (`scripts/sprites.gd`, ponto do pé em `Sprites.CATALOG`; unidades por `UnitLook`, com vistas `<kind>_front` e `<kind>_back` olhando para a direita); o que ainda não tem arte é figura 2D provisória em `scripts/figure.gd` (paleta `Figure.P`, contorno `Figure.OUTLINE`). Sprite espelhado é `Sprite2D` com `flip_h`, nunca `draw_texture_rect` com largura negativa.
- Arte pintada (gerada com IA pelas regras da [ADR 0004](adr/0004-visual-2d-isometrico.md)): o original fica intacto (lotes 1 e 2 em `assets/originais/`; do lote 3 em diante no Drive do Pedro, em `milkyway-2d/originais-arte/lote-N/`, pela [ADR 0006](adr/0006-originais-de-arte-fora-do-git.md)), a versão do jogo sai de `tools/clean_art.py` para `assets/jogo/`, e cada peça tem linha em `assets/ORIGEM.md` com a limpeza feita. Sprites no dobro do tamanho do zoom 1 (tile de 256 × 128 px), contorno `#2a1b2e`, ponto do pé registrado em `Sprites.CATALOG`.
- Imagens de referência mandadas por Pedro servem para estilo e classe; não entram no repositório.
- Shader 2D (`canvas_item`) usa no máximo 7 texturas próprias (`WorldMap.MAX_SHADER_SAMPLERS`): no celular o WebGL 2 tem 16 unidades e o Godot Compatibility guarda a 0 e as 8 de cima, então a 8ª textura em diante lê o que o Godot deixou ali (mapa de normais lilás, branco, SDF). Várias texturas do mesmo tamanho vão juntas num `Texture2DArray`, como o chão (`WorldMap.GROUND_LAYERS`). No computador há 32 unidades e o erro não aparece; o teste de fumaça confere o limite.
- Nada de asset de terceiros nem de personagens, nomes ou marcas de outros jogos. Se um asset de fora for aprovado no futuro, registre origem e licença em [domains/arte-e-assets.md](domains/arte-e-assets.md).

## Testes e verificação

- `tests/smoke_test.gd` cobre as regras principais. Uma regra nova ganha uma checagem lá (e `EXPECTED_CHECKS` sobe junto).
- Todo PR roda `tools/build_web.sh` no CI.

## Commits, branches e PRs

- Trabalho em branch própria, integrado por PR com merge em `main`, só com o sim do Pedro.
- Descrição do PR em português com o que muda, como foi verificado e quais documentos não mudaram e por quê.
- Todo PR que mude comportamento atualiza `docs/CURRENT_STATE.md`, `docs/CHANGELOG.md` e, quando couber, `docs/NEXT_STEPS.md` e o domínio afetado.
- Decisões de arquitetura viram ADR em `docs/adr/` e uma linha em `docs/DECISIONS.md`.

## Documentação viva

- Antes de mudar código, leia `README.md`, `docs/PROJECT_CONTEXT.md`, `docs/CURRENT_STATE.md`, `docs/ARCHITECTURE.md`, `docs/CONVENTIONS.md`, `docs/NEXT_STEPS.md` e o domínio afetado.
- O código é a fonte de verdade dos números. Os documentos descrevem as regras e apontam para onde elas vivem.
- Cada documento traz no topo a data e o commit ou branch da última revisão.
