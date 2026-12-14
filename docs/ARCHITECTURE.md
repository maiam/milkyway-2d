# Arquitetura

> Documento vivo. Atualize quando a estrutura de arquivos, o ciclo de jogo ou o fluxo de dados mudarem.
> Última revisão: 2026-12-14, no PR do lote 3 no jogo (unidades pintadas); cena 2D pela [ADR 0007](adr/0007-cena-2d-isometrica.md). Decisões anteriores em [ADR 0002](adr/0002-migracao-para-godot-e-mundo-grande.md) e [ADR 0003](adr/0003-implementacao-godot.md). O protótipo Phaser anterior está descrito na [ADR 0001](adr/0001-arquitetura-atual.md).

## Visão geral

Projeto Godot 4.8 em GDScript, renderizador Compatibility, exportado para a web. A cena é 2D isométrica ([ADR 0007](adr/0007-cena-2d-isometrica.md)). Cenário, ouro, posto e unidades usam a arte pintada de `assets/jogo/`; forte, torre, carga e efeitos são desenhados por código até a arte deles chegar. O mapa é gerado por código na abertura.

```
project.godot            configuração (janela 1280×720, horizontal, gl_compatibility, física a 30 Hz)
export_presets.cfg       preset "Web" → build/web/index.html, sem threads
scenes/main.tscn         nó raiz com scripts/main.gd
scripts/
  rules.gd        Rules        regras e números de balanceamento (fonte de verdade)
  iso.gd          Iso          projeção isométrica 2:1 (tile ↔ pixel do mundo 2D, altura, elipse no chão)
  sprites.gd      Sprites      sprites pintados de assets/jogo/: catálogo, ponto do pé, nós Sprite2D, sombra
  unit_look.gd    UnitLook     corpo pintado da unidade: vista de frente ou de costas, espelho e carga nas costas
  figure.gd       Figure       arte provisória desenhada em código: forte e torre; paleta e cores dos times
  world_map.gd    WorldMap     geração do labirinto, grade, busca de caminho, colisão, visual do terreno
  entity.gd       Entity       estado e visual de uma unidade, construção ou veio de ouro
  match.gd        Match        simulação da partida: ordens, IA, coleta, combate, ondas, fim
  rts_camera.gd   RtsCamera    Camera2D: pan, zoom, limites, conta tela ↔ tile
  player_input.gd PlayerInput  mouse, teclado e toque: seleção, ordens, posicionamento da torre
  hud.gd          Hud          interface na tela (recursos, avisos, cartas, seleção, pausa e fim)
  minimap.gd      Minimap      minimapa clicável
  overlay.gd      Overlay      barras de vida e retângulo de seleção
  effects.gd      Effects      marcadores, projéteis, poeira, queda de árvore, morte, fantasma da torre
  main.gd         Main         monta tudo e liga os sinais
shaders/        ground (chão: texturas e terrenos, canvas_item)
assets/jogo/    arte limpa que entra no build (gerada por tools/clean_art.py)
assets/originais/ originais da IA dos lotes 1 e 2, fora do build (.gdignore); do lote 3 em diante no Drive (ADR 0006)
tests/smoke_test.gd         teste de fumaça das regras (roda sem tela)
tools/build_web.sh          importa, testa e exporta
tools/preview.sh            grava quadros em PNG sem tela (Xvfb), para conferir a arte (MW_FOCUS, MW_ZOOM, MW_SELECT_ALL, MW_DEMO)
tools/clean_art.py          limpa os originais de arte para assets/jogo/
.github/workflows/web.yml   CI do build web; publicação só manual
```

## Coordenadas

- A lógica roda num plano 2D: `Vector2(x, y)` em tiles. `1 tile = 1 unidade`.
- O desenho fica em pixels do mundo 2D no zoom 1: `Iso.to_screen(p)` = ((x − y) × 64, (x + y) × 32); `Iso.from_screen` volta. Altura (projéteis, barras de vida) sobe `Iso.PX_PER_UNIT` (≈ 90,5 px) por tile. A câmera (`RtsCamera.map_to_screen` e `ground_point`) leva da tela ao tile e volta.
- Valores portados do Phaser, que estavam em pixels, são convertidos com `Rules.PX = 1/32`.
- `WorldMap.cell_center(cell)` e `Entity.pos` ligam grade e mundo. Cada entidade fica no seu ponto do pé (`position = Iso.to_screen(pos)`).

## Fluxo de uma partida

1. `Main._ready` cria o nó `World` (Y-sort, texturas com mipmaps), põe nele `Match` (que cria o `WorldMap` no `_init`) e `Effects`, cria câmera, `PlayerInput`, `Hud`, `Overlay` e liga os sinais.
2. `Match.start(seed)` gera o mapa, cria posto, forte, veios, unidades iniciais e põe os pescadores para coletar.
3. `Match._physics_process` (30 Hz), se não estiver pausado nem encerrado: ondas por tempo (`_raids`), `_think` de cada unidade (aggro, ordem atual), torres, separação, colisão com a grade e limpeza dos mortos.
4. `Match` avisa o resto por sinais: `notice` (texto para o jogador), `resources_changed`, `shot` (projétil), `entity_removed`, `tree_felled`, `ended(won)`.
5. `PlayerInput` traduz entrada em chamadas a `Match.command`, `Match.buy` e `Match.place_tower`. O HUD também chama `buy` pelos botões.

## Mapa

- `WorldMap.generate(seed)` produz uma grade de células `OPEN`, `TREE`, `STUMP`, `ROCK`, `BUILDING` e `GOLD`, com RNG próprio (`hash(seed)`), por isso é determinística.
- Busca de caminho: `AStarGrid2D` atualizado a cada `set_cell` (árvore cortada vira toco e libera o caminho; construção ocupa células).
- Visual ([ADR 0007](adr/0007-cena-2d-isometrica.md)): um `Sprite2D` por árvore, rocha e toco, agrupados por pedaço de 16 × 16 tiles; um nó plano por pedaço desenha as sombras e guarda os enfeites (`z_index` −5); pedaços alterados são refeitos. O chão é um `Polygon2D` grande (`z_index` −10) com `ground.gdshader`, que recebe duas imagens de 96 × 96 com o terreno de cada tile. Variações de árvore e rocha e os enfeites do chão (`WorldMap.decorations`, só visuais) saem de um hash do tile, não do gerador do mapa, então não mudam o labirinto.

## Arte

- Ordem de desenho: `World`, `Match`, `WorldMap`, os pedaços do mapa e `Effects` têm Y-sort, então tudo que fica de pé se ordena pelo ponto do pé. O que fica no chão usa `z_index`: chão −10, sombras e enfeites −5, anel de seleção e marcadores −4; projéteis e poeira 2, por cima.
- Sprites: `Sprites.node(id, flip, scale)` cria um `Sprite2D` com origem no pé; a arte é pintada no dobro do zoom 1 (`Iso.SPRITE_SCALE`), daí os mipmaps no nó `World`. Um retângulo de largura negativa (ou um `draw_set_transform` espelhado) em `draw_texture_rect` saiu como caixa branca no Compatibility; o espelho usa `flip_h` do `Sprite2D`.
- Corpo das unidades (`UnitLook`): dois `Sprite2D` (frente e costas) e um nó que desenha a carga. `Entity.face` vira as duas vistas por `flip_h` (`Sprites.set_flip`, que corrige o deslocamento do pé), e as costas aparecem quando a unidade sobe a tela. O corpo achata ao levar dano, balança ao andar e se inclina e avança no golpe (rotação e posição do `UnitLook`, nunca escala negativa).
- Arte provisória (`Figure`): polígonos com gradiente de cima para baixo e contorno `#2a1b2e` com antialias, para o forte e a torre; `UnitLook` usa a mesma paleta para a carga. `Entity` usa `Sprite2D` para o posto e os três estados do ouro.
- Clique: tudo fica de pé acima do chão; `PlayerInput.pick_point` troca o ponto do chão pela posição da entidade mais à frente cuja caixa na tela (do chão até `Entity.top_height()`) contém o clique.

## Interface

- `Hud` é um `CanvasLayer` com `Control`s montados por código. `Hud.blocks(pos)` diz se um ponto da tela está sobre a interface, para o `PlayerInput` ignorar.
- `canvas_items` com `expand`: a interface acompanha o tamanho da janela. O fundo fora do chão é a cor padrão de limpeza do `project.godot`.

## Fontes de verdade

| Assunto | Onde |
| --- | --- |
| Números de balanceamento, nomes exibidos, custos, atalhos | `scripts/rules.gd` |
| Forma do mapa | `scripts/world_map.gd` + `Rules.MAP_SEED` |
| Aparência | `scripts/sprites.gd`, `scripts/unit_look.gd` e `assets/jogo/` (arte pintada), `scripts/figure.gd` (provisória) e `shaders/ground.gdshader` |
| Projeção da tela | `scripts/iso.gd` |
| Textos de aviso | `scripts/match.gd` e `scripts/player_input.gd` (sinal `notice`) |
| Textos da interface | `scripts/hud.gd` |
