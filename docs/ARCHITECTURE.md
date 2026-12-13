# Arquitetura

> Documento vivo. Atualize quando a estrutura de arquivos, o ciclo de jogo ou o fluxo de dados mudarem.
> Última revisão: 2026-12-13, sobre o commit `ac13281` (PR #8). Decisões em [ADR 0002](adr/0002-migracao-para-godot-e-mundo-grande.md) e [ADR 0003](adr/0003-implementacao-godot.md). O protótipo Phaser anterior está descrito na [ADR 0001](adr/0001-arquitetura-atual.md).

## Visão geral

Projeto Godot 4.8 em GDScript, renderizador Compatibility, exportado para a web. Não há asset importado além do ícone: modelos, materiais e mapa são gerados por código na abertura.

```
project.godot            configuração (janela 1280×720, horizontal, gl_compatibility, física a 30 Hz)
export_presets.cfg       preset "Web" → build/web/index.html, sem threads
scenes/main.tscn         nó raiz com scripts/main.gd
scripts/
  rules.gd        Rules        regras e números de balanceamento (fonte de verdade)
  iso.gd          Iso          projeção isométrica 2:1 (tile ↔ tela, base da câmera, tamanho do pixel)
  sprites.gd      Sprites      sprites pintados de assets/jogo/: catálogo, ponto do pé, quadros e materiais
  art.gd          Art          paleta, materiais, construtor de malhas (Kit) e modelos procedurais (unidades, forte, torre)
  world_map.gd    WorldMap     geração do labirinto, grade, busca de caminho, colisão, visual do terreno
  entity.gd       Entity       estado e visual de uma unidade, construção ou veio de ouro
  match.gd        Match        simulação da partida: ordens, IA, coleta, combate, ondas, fim
  rts_camera.gd   RtsCamera    câmera ortográfica isométrica: pan, zoom, limites
  player_input.gd PlayerInput  mouse, teclado e toque: seleção, ordens, posicionamento da torre
  hud.gd          Hud          interface na tela (recursos, avisos, cartas, seleção, pausa e fim)
  minimap.gd      Minimap      minimapa clicável
  overlay.gd      Overlay      barras de vida e retângulo de seleção
  effects.gd      Effects      marcadores, projéteis, poeira, queda de árvore, morte, fantasma da torre
  main.gd         Main         monta tudo e liga os sinais
shaders/        toon, outline, ground (texturas e terrenos), sprite, blob_shadow
assets/jogo/    arte limpa que entra no build (gerada por tools/clean_art.py)
assets/originais/ originais da IA dos lotes 1 e 2, fora do build (.gdignore); do lote 3 em diante no Drive (ADR 0006)
tests/smoke_test.gd         teste de fumaça das regras (roda sem tela)
tools/build_web.sh          importa, testa e exporta
tools/preview.sh            grava quadros em PNG sem tela (Xvfb), para conferir a arte
tools/clean_art.py          limpa os originais de arte para assets/jogo/
.github/workflows/web.yml   CI do build web; publicação só manual
```

## Coordenadas

- A lógica roda num plano 2D: `Vector2(x, y)` em tiles, onde `y` é o eixo Z do mundo 3D. `1 tile = 1 unidade`.
- Valores portados do Phaser, que estavam em pixels, são convertidos com `Rules.PX = 1/32`.
- `WorldMap.cell_center(cell)` e `Entity.pos` ligam grade e mundo. A altura (Y) é só visual.

## Fluxo de uma partida

1. `Main._ready` cria `Match` (que cria o `WorldMap` no `_init`), câmera, luz, `PlayerInput`, `Hud`, `Overlay`, `Effects` e liga os sinais.
2. `Match.start(seed)` gera o mapa, cria posto, forte, veios, unidades iniciais e põe os pescadores para coletar.
3. `Match._physics_process` (30 Hz), se não estiver pausado nem encerrado: ondas por tempo (`_raids`), `_think` de cada unidade (aggro, ordem atual), torres, separação, colisão com a grade e limpeza dos mortos.
4. `Match` avisa o resto por sinais: `notice` (texto para o jogador), `resources_changed`, `shot` (projétil), `entity_removed`, `tree_felled`, `ended(won)`.
5. `PlayerInput` traduz entrada em chamadas a `Match.command`, `Match.buy` e `Match.place_tower`. O HUD também chama `buy` pelos botões.

## Mapa

- `WorldMap.generate(seed)` produz uma grade de células `OPEN`, `TREE`, `STUMP`, `ROCK`, `BUILDING` e `GOLD`, com RNG próprio (`hash(seed)`), por isso é determinística.
- Busca de caminho: `AStarGrid2D` atualizado a cada `set_cell` (árvore cortada vira toco e libera o caminho; construção ocupa células).
- Visual: um `MultiMeshInstance3D` de sprites por tipo de objeto em cada pedaço de 16 × 16 tiles, mais um de sombras; pedaços alterados são reconstruídos. O chão é um plano texturizado abaixo de y = 0, com duas imagens de 96 × 96 que dizem o terreno de cada tile ([ADR 0005](adr/0005-lote-1-na-cena-3d.md)). Variações de árvore e rocha e os enfeites do chão (`WorldMap.decorations`, só visuais) saem de um hash do tile, não do gerador do mapa, então não mudam o labirinto.

## Arte

- `Art.Kit` junta primitivas (caixas arredondadas, esferas, cilindros, cones, rochas irregulares) numa só malha com cor por vértice e gradiente.
- Materiais: `toon.gdshader` (sem iluminação do motor; faixa de luz, sombra fria, aro), `outline.gdshader` (casco invertido no `next_pass`), `ground.gdshader` e `blob_shadow.gdshader`.
- No Compatibility, `INSTANCE_CUSTOM` em MultiMesh saiu preto nos testes; a tonalidade por instância usa `use_colors` e `COLOR`.
- Sprites (ADR 0005): `Sprites.quad(id)` é um quadro do tamanho da imagem (`Iso.PIXEL_SIZE` por pixel) com o pé na origem; a base `Iso.camera_basis()` deixa o quadro de frente para a câmera, e o buffer de profundidade ordena pelo pé. `sprite.gdshader` usa corte de alfa, então os sprites ficam na passada opaca, e as sombras transparentes desenham por cima do chão e atrás deles.
- Clique: na vista isométrica, construções e minas ficam de pé acima do terreno; `PlayerInput.pick_point` troca o ponto do chão pelo centro delas quando o clique cai na caixa da tela delas.

## Interface

- `Hud` é um `CanvasLayer` com `Control`s montados por código. `Hud.blocks(pos)` diz se um ponto da tela está sobre a interface, para o `PlayerInput` ignorar.
- `canvas_items` com `expand`: a interface acompanha o tamanho da janela; no celular, `scaling_3d_scale` cai para 0,7 para poupar GPU.

## Fontes de verdade

| Assunto | Onde |
| --- | --- |
| Números de balanceamento, nomes exibidos, custos, atalhos | `scripts/rules.gd` |
| Forma do mapa | `scripts/world_map.gd` + `Rules.MAP_SEED` |
| Aparência | `scripts/sprites.gd` e `assets/jogo/` (arte pintada), `scripts/art.gd` (procedural) e `shaders/` |
| Projeção da tela | `scripts/iso.gd` |
| Textos de aviso | `scripts/match.gd` e `scripts/player_input.gd` (sinal `notice`) |
| Textos da interface | `scripts/hud.gd` |
