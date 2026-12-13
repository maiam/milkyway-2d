# Domínio: arte e assets

> Fonte de verdade: listas `assets`, `resourceArt` e `animatedUnits` e o método `preload` em `game.js`; `assets/draw.py`; origens no `README.md`.
> Última revisão: 2026-12-13, sobre o commit `abd1489`.

## Estilo atual

Pixel art em PNG RGBA, renderizada com `nearest-neighbor` (`pixelArt: true` no Phaser e `image-rendering: pixelated` no CSS). A direção de arte do "mundo novo" mudou; ver [DECISIONS.md](../DECISIONS.md) e [ADR 0002](../adr/0002-migracao-para-godot-e-mundo-grande.md).

## Inventário

| Arquivo | Tamanho | Origem | Usado em |
| --- | --- | --- | --- |
| `keep.png`, `keep-damaged.png` | 192 × 192 | `draw.py` | Posto do Alvorecer |
| `enemy.png`, `enemy-damaged.png` | 192 × 192 | `draw.py` | Forte rival |
| `tower.png` | 128 × 128 | `draw.py` | Torre e ícone do botão |
| `grass-0..3.png` | 64 × 64 | `draw.py` | Ladrilhos do terreno |
| `raider-0..2.png` | 192 × 192 | `draw.py` | Saqueador (parado e dois passos) |
| `lenhador/idle.png` | 256 × 64 (4 quadros) | Drive, pasta Peão | Peão |
| `lenhador/walk.png`, `chop.png`, `carry.png`, `carry-gold.png` | 384 × 64 (6 quadros) | Drive, pasta Peão | Peão |
| `lenhador/portrait.png` | 64 × 64 | Drive, pasta Peão | Botão de treinar peão |
| `guerreiro/idle.png` | 256 × 64 (4 quadros) | Drive, pasta milkyway-2d | Guarda |
| `guerreiro/walk.png`, `attack.png` | 384 × 64 (6 quadros) | Drive, pasta milkyway-2d | Guarda |
| `guerreiro/portrait.png` | 64 × 64 | Drive, pasta milkyway-2d | Botão de treinar guarda |
| `recursos/birch*.png`, `recursos/pine*.png` | 128 × 128 | Drive, pasta Árvores | Árvores (inteira, caída, toco) |
| `recursos/gold-rich.png`, `gold-low.png`, `gold-empty.png` | 128 × 128 | Drive, pasta Ouro | Veios de ouro |

Os links das pastas do Drive estão no `README.md`.

## Assets órfãos

Gerados por `draw.py` e não carregados pelo jogo: `worker-0..2.png`, `guard-0..2.png`, `tree-0..2.png`, `gold.png` (10 arquivos). Foram substituídos pelas folhas do Drive nos PRs #2, #4 e #5.

## Pontos de ancoragem

O sprite é desenhado com a origem no pé da entidade (`setOrigin(0.5, âncora)`), e a profundidade é o `y`:

| Tipo | Âncora vertical |
| --- | --- |
| Unidades animadas (64 px) | 51 / 64 |
| Saqueador (192 px) | 163 / 192 |
| Recursos (128 px) | 114 / 128 (árvore caída: origem x em 24 / 128) |
| Torre (128 px) | 113 / 128 |
| Posto e forte (192 px) | 173 / 192 |

Um sprite novo precisa respeitar essas âncoras ou atualizar `spawn`.

## Como adicionar uma animação

1. Folha horizontal com quadros de 64 × 64 px, alinhados pelo ponto de apoio dos pés.
2. Um arquivo por estado em `assets/<personagem>/`.
3. Registrar estados, quadros e fps em `animatedUnits` (`game.js`).
4. Registrar a origem no README e nesta página.
