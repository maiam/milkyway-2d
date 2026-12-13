# Domínio: mapa e câmera

> Fonte de verdade: constantes `WIDTH`, `HEIGHT`, `BRIDGE`, `BANK_LEFT`, `BANK_RIGHT`, `mapZoom` e os métodos `makeTerrain`, `reset`, `validPoint`, `mapView`, `centerMap` e `updateCameraButtons` em `game.js`; regras de `#field`, `.shell` e `@media (orientation: portrait)` em `style.css`.
> Última revisão: 2026-12-13, sobre o commit `abd1489`.

## Mapa

- Tamanho fixo: 1152 × 640 px. Um único mapa, sem geração procedural.
- Desenhado uma vez em `makeTerrain`, numa textura canvas `valley`, com gerador aleatório de semente fixa `'alvorecer'` (o mapa é sempre igual):
  - grama em ladrilhos de 64 × 64 px (`grass-0..3`);
  - estrada de terra de (34, 438) a (1118, 405), passando pela ponte;
  - 140 tufos decorativos;
  - rio vertical que segue a linha `shore` (x entre cerca de 516 e 556) com cerca de 86 px de largura, em quatro camadas de cor, e 77 reflexos;
  - ponte de madeira entre x 523 e 645, y 310 e 366.
- Margem esquerda: jogador (posto, 3 veios, árvores). Margem direita: inimigo (forte, 3 veios, árvores).

## Constantes do rio

| Constante | Valor | Uso |
| --- | --- | --- |
| `BRIDGE` | 337 | Linha central da ponte (y) usada na travessia |
| `BANK_LEFT` | 525 | Fim da margem esquerda (x) para movimento e torres |
| `BANK_RIGHT` | 635 | Início da margem direita (x) |

Essas constantes aproximam o desenho do rio, que é irregular. Mudar o traçado do rio em `makeTerrain` exige revisar as três.

## Área caminhável

`validPoint` limita destinos a x de 15 a 1137 e y de 83 a 626. A faixa de cima (y < 83) não aceita destinos. Dentro da faixa do rio, só a altura da ponte (±15 px) é aceita.

## Câmera

A câmera não usa `this.cameras` do Phaser. Funciona assim:

1. O canvas tem sempre 1152 × 640 px internos.
2. `style.css` estica o canvas na tela com `object-fit: cover` e aplica `transform: scale(var(--map-zoom))`, com `--map-zoom = 1.5`.
3. `--map-position` (porcentagens) escolhe que parte do mapa aparece; é calculado por `centerMap` a partir de `this.mapPosition` (de 0 a 1 em cada eixo).
4. `mapView(largura, altura)` reproduz essa conta em JavaScript: escala = `max(largura / 1152, altura / 640) × 1,5`, e devolve a área visível do mapa.
5. O ponteiro é convertido em coordenadas do mapa com `pointerOn` (que corrige a tela girada) e `mapView`.

Movimento da visão:

- Botões de seta e teclas de seta deslocam a visão em um terço da área visível.
- Cada par de setas só aparece se o mapa não couber naquele eixo (sobra maior que 2 px).
- A partida começa centrada no posto (230, 320). Redimensionar a janela não recentraliza.

## Orientação

- O jogo é sempre horizontal. Em retrato, `.shell` é girado 90° por CSS e `pointerOn` troca os eixos do ponteiro.
- O botão de tela cheia tenta travar a orientação em paisagem (`screen.orientation.lock`), quando o navegador permite.

## Limites conhecidos

Ver dívidas 3 e 4 em [CURRENT_STATE.md](../CURRENT_STATE.md). A migração para a câmera do Phaser está em [NEXT_STEPS.md](../NEXT_STEPS.md) e depende da decisão sobre o "mundo novo" em [DECISIONS.md](../DECISIONS.md).
