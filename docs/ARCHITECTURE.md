# Arquitetura

> Documento vivo. Atualize quando a estrutura de arquivos, o ciclo de jogo ou o fluxo de dados mudarem.
> Última revisão: 2026-12-13, sobre o commit `abd1489`. Decisão registrada em [adr/0001-arquitetura-atual.md](adr/0001-arquitetura-atual.md).
>
> Este documento descreve o protótipo Phaser que roda hoje. A migração para Godot já foi decidida ([ADR 0002](adr/0002-migracao-para-godot-e-mundo-grande.md)); quando ela acontecer, este documento passa a descrever a versão Godot.

## Visão geral

```
index.html  ── carrega ──> node_modules/phaser/dist/phaser.min.js  (Phaser global)
     │                     style.css                              (layout, câmera em CSS)
     └── <script type="module"> game.js
                                  ├── constantes e tabelas de dados
                                  ├── funções utilitárias
                                  ├── bindFullscreen()
                                  ├── class Valley extends Phaser.Scene  (única cena)
                                  └── new Phaser.Game({type: CANVAS, canvas: #field, 1152×640})
assets/  PNGs carregados no preload; draw.py gera a arte original
```

Não há backend, build, bundler nem dependências além do `phaser@3.90.0`. O servidor local é `python3 -m http.server 3000`.

## Arquivos

| Arquivo | Responsabilidade |
| --- | --- |
| `index.html` | Estrutura da página: canvas `#field`, botões de partida (`#restart`, `#pause`, `#fullscreen`), comandos (`#worker`, `#guard`, `#tower`), setas de câmera (`#pan-*`) e o bloco `.visually-hidden` com o HUD textual |
| `style.css` | Ocupa a viewport, gira a página em retrato, aplica zoom e posição do mapa via variáveis CSS `--map-zoom` e `--map-position`, estiliza botões |
| `game.js` | Todo o jogo: dados, entrada, simulação, IA, desenho de efeitos e atualização do HUD |
| `assets/` | Sprites. Ver [domains/arte-e-assets.md](domains/arte-e-assets.md) |
| `package.json` | Dependência do Phaser e o script `npm start` |

## Organização de `game.js`

1. **Constantes do mundo** (linhas 1 a 10): `WIDTH`, `HEIGHT`, `BRIDGE`, `BANK_LEFT`, `BANK_RIGHT`, `mapZoom`.
2. **Tabelas de dados** (linhas 12 a 48): lista de assets, animações (`workerAnimations`, `guardAnimations`, `animatedUnits`), custos (`cards`), nomes exibidos (`names`) e vida e raio (`stats`). Estas tabelas são a fonte de verdade dos números do jogo.
3. **Utilitários** (linhas 49 a 110): `distance`, `clamp`, `isUnit`, `isResource`, `texture` (escolhe o sprite pelo estado), `pointerOn` (coordenadas com a tela girada), `describeButton`, `bindFullscreen`.
4. **Cena `Valley`** (linhas 112 a 693):
   - `preload` e `create`: carregam assets, desenham o terreno (`makeTerrain`), criam camadas de efeitos e seleção, chamam `reset` e `bindControls`.
   - `reset`: estado inicial da partida (recursos, entidades, posições).
   - `spawn`: cria uma entidade e sua imagem Phaser.
   - Câmera: `mapView`, `centerMap`, `updateCameraButtons`.
   - Entrada: `bindControls`, `bounds`, `hit`, `canHit`, `command`.
   - Regras: `validPoint`, `canAfford`, `pay`, `buy`, `towerFits`, `cancelTower`, `placeTower`, `togglePause`, `announceMatchState`.
   - Simulação: `move`, `nearestEnemy`, `fight`, `gather`, `update`.
   - Desenho: `drawUnitAnimation`, `drawEffects`, `updateHud`.
5. **Inicialização** (linhas 695 a 703): `new Phaser.Game` com renderizador CANVAS, `pixelArt: true` e sem áudio.

## Modelo de dados

Cada coisa no mapa é uma **entidade**: um objeto simples guardado em `this.entities`.

| Campo | Significado |
| --- | --- |
| `kind` | `keep`, `enemy`, `tower`, `worker`, `guard`, `raider`, `tree`, `gold` |
| `side` | `blue` (jogador), `red` (inimigo) ou `neutral` (recursos) |
| `x`, `y` | Posição em pixels do mapa (o pé da entidade) |
| `health`, `maxHealth`, `radius` | De `stats[kind]` |
| `order` | `null` ou `{type: 'move' \| 'attack' \| 'gather', target}` |
| `cooldown`, `flash`, `strike`, `swingUntil` | Tempo de recarga e efeitos visuais de ataque |
| `stock` | Estoque de recurso (árvore 120, ouro 160); `undefined` para não recursos |
| `cargo`, `material` | Carga que o peão carrega e de que tipo |
| `animation`, `animationTime`, `pose` | Estado de animação das unidades animadas |
| `rush` | Saqueador enviado em onda, que marcha até o posto |
| `image` | O `Phaser.GameObjects.Image` correspondente |

O estado da partida fica na própria cena: `resources`, `selected`, `elapsed`, `nextRaid`, `paused`, `ended`, `placing`, `drag`, `marker`, `cursor`, `notice`, `keep`, `fort`, `mapPosition`.

## Ciclo de jogo

`update(_, ms)` roda a cada quadro, exceto pausado ou encerrado:

1. `dt` limitado a 0,05 s; `elapsed` avança.
2. Se chegou a hora, envia uma onda de saqueadores.
3. Para cada entidade viva: recursos trocam de sprite pelo estoque; unidades executam a ordem (`move`, `gather`, `attack`) ou procuram inimigo próximo; torres atacam o inimigo mais próximo; a imagem é reposicionada com profundidade igual a `y`.
4. Remove entidades mortas e limpa a seleção.
5. Desenha seleção, barras de vida, golpes, marcador de ordem, retângulo de seleção e prévia da torre.
6. Atualiza o HUD a cada 0,16 s.
7. Verifica vitória ou derrota.

## Coordenadas e câmera

O mundo tem 1152 × 640 px e o canvas também. A "câmera" não é a do Phaser: o CSS amplia o canvas (`object-fit: cover` e `scale(1.5)`) e desloca o enquadramento com `--map-position`. Para converter o ponteiro em coordenadas do mapa, `bindControls` usa `pointerOn` (que corrige a rotação em retrato) e `mapView` (que reproduz a escala e o deslocamento do CSS). Qualquer mudança em `style.css` no `#field` precisa ser espelhada em `mapView`, e vice-versa. Ver [domains/mapa-e-camera.md](domains/mapa-e-camera.md).

## Fontes de verdade

| Assunto | Fonte de verdade |
| --- | --- |
| Números do jogo (custos, vida, raio) | Tabelas `cards` e `stats` em `game.js` |
| Dano, alcance, recarga, velocidade | Literais em `fight`, `move`, `nearestEnemy` e `update` em `game.js` (dívida: ver [CURRENT_STATE.md](CURRENT_STATE.md)) |
| Nomes exibidos | Tabela `names` em `game.js` |
| Geometria do rio e da ponte | `BRIDGE`, `BANK_LEFT`, `BANK_RIGHT` e o traçado `shore` em `makeTerrain` |
| Posições iniciais | `reset` em `game.js` |
| Textos de rótulo e atalhos dos botões | `index.html` (precisam bater com `cards` e com `bindControls`) |
| Arte original | `assets/draw.py`; arte do Drive: pastas citadas no README |

Os documentos em [domains/](domains/) descrevem essas regras em português, mas o código manda. Ao mudar um número, atualize o documento do domínio no mesmo PR.
