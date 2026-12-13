# Construções

Pedido = estilo base ([README.md](README.md)) + enquadramento abaixo + assunto. Negativo do README, acrescentando `scenery, landscape, surrounding ground, trees around, characters, cast shadow on background, multiple buildings`.

## Enquadramento

```text
Single isolated game building, seen in a classic 2:1 isometric game view from about 30 degrees above, standing on a flat stone base shaped as a diamond that matches its square footprint of whole isometric tiles, with one corner pointing at the viewer, entrance on the front-right face. Chunky toy-like proportions, thick bevelled shapes, thick uniform dark plum outline as thick as on the trees and rocks. No flags or banners on poles. Centered and fully visible with empty margin around it. Plain pure white background, nothing else in the image.
```

## Peças

| ID | Peça | Ocupa | Lote |
| --- | --- | --- | --- |
| E-01 | Posto do Alvorecer, inteiro | 3 × 3 | 1 |
| E-02 | Posto, ferido | 3 × 3 | 4 |
| E-03 | Posto, em ruínas | 3 × 3 | 4 |
| E-04 | Forte dos lagartos, inteiro | 3 × 3 | 4 |
| E-05 | Forte, ferido | 3 × 3 | 4 |
| E-06 | Forte, em ruínas | 3 × 3 | 4 |
| E-07 | Torre de vigia, inteira | 2 × 2 | 4 |
| E-08 | Torre, ferida | 2 × 2 | 4 |
| E-09 | Torre, em ruínas | 2 × 2 | 4 |

O fantasma da torre (posicionamento) sai da E-07 por shader no Godot e não precisa de pedido. Bandeiras em mastro ficam fora das construções e entram como sprite animado separado no Godot: no lote 1 a bandeira do Posto sumiu na 2ª versão, e assim ela pode tremular.

Desde o lote 2 o enquadramento pede a base de pedra em losango (que no Posto aprovado mostrou bem a área ocupada e casa com tiles inteiros de 128 × 64) e o contorno tão grosso quanto o da natureza, porque o Posto veio com contorno mais fino. Anexe a E-01 aprovada como imagem de estilo das outras construções.

### E-01 Posto do Alvorecer

```text
Subject: a cozy human outpost keep on a square base of three by three tiles. Sturdy pale cream stone base, warm wooden beams, steep chunky blue tiled roofs on a main hall and on one small corner tower, blue and yellow cloth trim under the roof edges, wooden double door, warm lit windows.
```

### E-04 Forte dos lagartos

Depois do Posto aprovado, anexe-o como imagem de estilo.

```text
Subject: a tribal lizardman fort on a square base of three by three tiles. Ring of sharpened wooden log palisade, mud walls, central hut with a thick red-dyed thatched roof, bone decorations, a big bone skull over the gate, red cloth hanging on the walls.
```

### E-07 Torre de vigia

```text
Subject: a small human watchtower on a square base of two by two tiles. Square pale cream stone base, wooden upper lookout platform with a railing, small pointed blue tiled roof, a small mounted crossbow on the platform, wooden ladder.
```

### Estados ferido e em ruínas

Sempre a partir da imagem inteira aprovada daquela construção, por imagem para imagem com força média, mantendo enquadramento e tamanho.

Ferido (E-02, E-05, E-08):

```text
Subject: the same building, damaged: cracked walls, missing roof tiles, roof slightly tilted, a few broken planks, small wisps of gray smoke.
```

Em ruínas (E-03, E-06, E-09):

```text
Subject: the same building reduced to low ruins: collapsed walls, scattered stones and broken beams, only the base outline still standing, a little smoke.
```

## Dicas

- O Posto é a peça da fatia de estilo: aprove ele antes de gerar as outras construções.
- A base precisa caber no losango da área ocupada; telhado e bandeira podem passar para cima.
