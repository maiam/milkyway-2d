# ADR 0007: Cena 2D isométrica (etapa 1 da ADR 0004)

- **Status:** aceita (escolha do Pedro em 2026-12-13: "Cena 2D")
- **Data:** 2026-12-13
- **Relação:** cumpre a etapa 1 e os itens 1, 2, 3, 6 e 7 da decisão da [ADR 0004](0004-visual-2d-isometrico.md), que passa a aceita. Substitui a [ADR 0005](0005-lote-1-na-cena-3d.md) (cena 3D com câmera isométrica e sprites).

## Contexto

Depois do lote 2, ficou uma decisão aberta: refazer a apresentação como cena `Node2D` antes da arte das unidades (etapa 1 da ADR 0004) ou seguir na cena 3D com sprites da ADR 0005 até a arte das unidades chegar. Pedro escolheu "Cena 2D".

A simulação já rodava num plano 2D em tiles; o 3D era só apresentação. Os lotes 1 e 2 já estavam limpos e com ponto do pé registrado em `scripts/sprites.gd`. Sete unidades, o forte e a torre ainda não têm arte pintada.

## Decisão

1. **Mundo `Node2D` com projeção 2:1.** `scripts/iso.gd` faz a conta: o tile (x, y) fica em ((x − y) × 64, (x + y) × 32) px no zoom 1. A cena tem um nó `World` com Y-sort; dentro dele, `Match` (com `WorldMap` e as entidades) e `Effects`, todos com Y-sort, então árvores, rochas, tocos, unidades, construções e a árvore que cai se ordenam juntos pelo pé.
2. **`Sprite2D` por objeto, não `TileMapLayer`.** Cada árvore, rocha e toco é um `Sprite2D` com origem no pé e um pequeno deslocamento, espelho, escala e tom tirados do hash do tile, como antes. O `TileMapLayer` não dá essa variação por célula. As sombras e os enfeites do chão ficam numa camada plana por pedaço de 16 × 16 tiles, abaixo de tudo que fica em pé. Pedaços alterados são refeitos.
3. **Chão num `Polygon2D` com shader `canvas_item`.** O mesmo `ground.gdshader`, agora convertendo os pixels do mundo de volta em tiles. Texturas, imagens de terreno e mistura por ruído não mudam.
4. **`RtsCamera` vira `Camera2D`.** Mesmos controles (arrastar, pinça, roda, setas, borda, minimapa). O zoom é dado em tiles visíveis na altura da tela (5,5 a 26). A câmera faz a conta tela ↔ tile ela mesma, para responder certo logo depois de se mover.
5. **Arte provisória desenhada em código.** As sete unidades, o forte e a torre são figuras 2D planas (`scripts/figure.gd`): chibi com contorno ameixa `#2a1b2e`, luz do alto à esquerda, costas quando sobem a tela, espelho para a esquerda, ferramenta que balança, carga de madeira ou ouro; forte e torre como blocos isométricos que racham ao levar dano. Ficam até a arte pintada das etapas 4 e 5 do plano. Projéteis, poeira, marcadores e o fantasma da torre também são 2D.
6. **A cena 3D sai no mesmo PR.** `scripts/art.gd` e os shaders `toon`, `outline`, `blob_shadow` e `sprite` foram removidos.

## Desvios da ADR 0004

- O item 3 (`TileMapLayer` com Y-sort) virou `Sprite2D` com Y-sort, pelo motivo do item 2 acima.
- Os sprites provisórios não são renders do 3D (`tools/render_sprites.gd` não foi feito): são desenhados em código, o que é mais simples e já segue o guia de estilo.
- O item 4 (separar `EntityView` de `Entity`) ficou para depois. `Entity` continua com estado e desenho; o desenho de unidades, forte e torre mora em `Figure`, o que já limita o acoplamento. Registrado como dívida em `CURRENT_STATE.md`.

## Consequências

- Um só mundo de desenho: a arte pintada de unidades e construções entra trocando `Figure` por sprites, sem mexer em câmera, entrada ou regras.
- As unidades ainda são simples perto do cenário pintado; o contraste fica até a arte das etapas 4 e 5.
- São cerca de 5 mil `Sprite2D` no mapa com Y-sort. O desempenho no celular precisa ser medido numa partida real.
- `Match.shot` continua mandando `Vector3` (x do mapa, altura em tiles, y do mapa); `Effects` converte para a tela.
- O teste de fumaça troca a checagem da câmera 3D por checagens da projeção 2D, da ida e volta tela ↔ tile da câmera e do Y-sort (28 verificações).

## Alternativas consideradas

- **Seguir na cena 3D com sprites até a arte das unidades (ADR 0005).** Ver a arte mais cedo, mas manter dois mundos e refazer câmera e entrada depois. Pedro escolheu a cena 2D.
- **`TileMapLayer` para árvores e rochas.** Menos nós, mas sem variação por célula; ver item 2.
- **Renders do 3D como sprites provisórios.** Pediria um pipeline de render só para arte que vai ser trocada.
