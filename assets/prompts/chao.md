# Chão

A IA pinta uma textura quadrada vista de cima. A emenda sem costura e o losango de 128 × 64 são feitos depois, à mão ou por script (girar 45° e achatar a altura pela metade). As transições entre terrenos também são feitas por script, a partir dessas texturas.

Pedido = estilo base ([README.md](README.md)) + enquadramento abaixo + assunto. Negativo do README, acrescentando `objects, trees, rocks, characters, buildings, perspective, horizon, shadows of objects, visible seams, grid lines`.

## Enquadramento

```text
Seamless tileable square ground texture seen straight from above, flat orthographic top-down view, even lighting with no cast shadows, soft painted strokes, low detail so it does not compete with units on top of it, edges continue naturally on every side.
```

## Peças

Na coluna "Referência", a peça aprovada do lote 1 que vai anexada como imagem de estilo. Os arquivos estão em [`../originais/lote-1/`](../originais/README.md).

| ID | Peça | Lote | Referência |
| --- | --- | --- | --- |
| C-01 | Grama 1 | 1 | Feita |
| C-02 | Grama 2 | 1 (adiantada) | Feita; vale pedir de novo maior e em PNG |
| C-03, C-04 | Grama 3 e 4 | 2 | C-01 Grama 1 |
| C-05 | Caminho | 1 | Feita |
| C-06 | Grama escura | 2 | C-01 Grama 1 |
| C-07 | Praça humana | 2 | C-05 Caminho |
| C-08 | Praça lagarta | 2 | C-05 Caminho |
| C-09 | Chão de floresta | 2 | C-01 Grama 1 |

### C-01 a C-04 Grama

```text
Subject: lush lime-green grass with soft painted patches of lighter and darker green and tiny grass blade strokes, the tufts scattered at random, never in rows or a regular grid.
```

Variações: acrescente ao fim `With a few tiny white flowers.` (C-02), `With slightly more yellow-green patches.` (C-03) e `With a few small darker green clover patches.` (C-04).

### C-05 Caminho

```text
Subject: packed sandy dirt path, warm light sand color, a few small pebbles, soft painted strokes.
```

### C-06 Grama escura

```text
Subject: darker, cooler deep green grass with soft painted patches and tiny blade strokes.
```

### C-07 Praça humana

```text
Subject: light cream flagstone plaza made of large rounded stones with thin dark grout lines, the same pale cream stone as the outpost base.
```

### C-08 Praça lagarta

```text
Subject: trampled khaki-brown mud ground with scattered bits of straw.
```

### C-09 Chão de floresta

```text
Subject: dark green forest floor with moss, fallen leaves and a few small roots.
```

## Dicas

- Teste cada textura repetida 3 × 3 antes de aprovar: emenda visível ou mancha que se repete demais denuncia o tile.
- Saturação mais baixa no chão do que nas unidades, como pede o guia de estilo.
- No lote 1 a C-01 saiu com tufos em fileiras e a borda de cima da C-05 mais escura: por isso as gramas pedem tufos ao acaso, e a luz por igual continua no enquadramento.
