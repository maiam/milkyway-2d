# Domínio: arte e assets

> Fonte de verdade: `scripts/sprites.gd` (sprites pintados e pontos do pé), `assets/jogo/` (arte limpa), `tools/clean_art.py` (limpeza), `scripts/figure.gd` (figuras 2D provisórias e paleta delas), `shaders/ground.gdshader`, `scripts/world_map.gd` (chão e blocos de sprites), `scripts/effects.gd`.
> Última revisão: 2026-12-14, no PR dos pedidos do lote 3, sobre o commit `850374c`.

## Direção

Pedido de Pedro (ADR 0002): "Supercell art style, stylized 3D cartoon, chunky vinyl toy proportions, exaggerated silhouettes, beveled edges, hand-painted gradients with soft matte PBR shading, clean outlines, vibrant high-contrast color palette, mobile game top-down readability."

Na cena 3D (até 2026-12-13) isso virou modelos procedurais com shader toon e contorno. Desde a [ADR 0007](../adr/0007-cena-2d-isometrica.md) o jogo é uma cena 2D isométrica: a direção vale para a arte pintada (sprites com contorno `#2a1b2e`, luz do alto à esquerda, paleta vibrante, leitura de cima) e para as figuras provisórias.

## 2D isométrico

Em 2026-12-13 Pedro pediu um plano para chegar a um visual 2D isométrico pintado, no estilo de jogos mobile como o Top Heroes (capturas só como referência, fora do repositório). O plano está na [ADR 0004](../adr/0004-visual-2d-isometrico.md), com guia de estilo e lista de peças em [plans/visual-2d-isometrico.md](../plans/visual-2d-isometrico.md). As regras de arte com IA valem desde o lote 1, e a cena `Node2D` da etapa 1 entrou com a [ADR 0007](../adr/0007-cena-2d-isometrica.md).

Os pedidos para a IA (estilo base, negativo, enquadramento por grupo e um pedido por peça, em seis lotes) estão em [`assets/prompts/`](../../assets/prompts/README.md). Cada peça gerada é registrada em [`assets/ORIGEM.md`](../../assets/ORIGEM.md). O lote 1 (11 peças) foi aprovado em 2026-12-13 e os originais estão em [`assets/originais/lote-1/`](../../assets/originais/README.md), sem mudança e fora do build (`.gdignore`). O que a revisão do lote 1 ensinou (contorno `#2a1b2e` uniforme, base plana, sem brilhos em estrela, fundo branco, imagem de referência por peça) já está nos pedidos, na seção "Lições do lote 1" de [`assets/prompts/README.md`](../../assets/prompts/README.md#lições-do-lote-1). O lote 2 (15 peças) foi aprovado em 2026-12-13; os originais estão em `assets/originais/lote-2/` e a versão limpa está no jogo (seção abaixo).

## Lotes 1 e 2 no jogo

Por pedido do Pedro ("Colocar o Lote 1 no jogo"), dez peças do lote 1 entraram no jogo ainda na cena 3D ([ADR 0005](../adr/0005-lote-1-na-cena-3d.md), hoje substituída pela [ADR 0007](../adr/0007-cena-2d-isometrica.md)):

- **Como entram:** `tools/clean_art.py` lê os originais e grava `assets/jogo/lote-1/`. Sprites com fundo e marca-d'água removidos, contorno escuro trocado por `#2a1b2e` e uma borda externa de espessura fixa, no dobro do tamanho do zoom 1 (um tile tem 256 px de largura). Chão sem emenda, com a luz desigual corrigida. O ponto do pé de cada sprite fica em `Sprites.CATALOG`.
- **Onde aparecem:** pinheiro e copa redonda nas florestas, toco nas árvores cortadas, as duas rochas nas paredes de pedra, ouro nos veios, Posto do Alvorecer, grama e caminho no chão.
- **Como são desenhados:** um `Sprite2D` por árvore, toco ou rocha, em blocos de 16 × 16 tiles com ordenação por Y, metade do tamanho pintado no zoom 1 e mipmaps. Cada um ganha espelho (`flip_h`), tamanho e tom um pouco diferentes, e uma sombra oval desenhada numa camada plana do bloco, junto com os enfeites.
- **Lote 2 ("Colocar o Lote 2 no jogo"):** o mesmo script grava `assets/jogo/lote-2/`. As árvores sorteiam entre três pinheiros e entre três copas redondas, e as rochas entre quatro peças (N-08 a N-11), por tile e sempre igual para o mesmo mapa. O veio de ouro troca no lugar entre cheio, com pouco e vazio conforme o estoque. Dez enfeites da folha N-15 (flores, tufos, cogumelos, pedrinhas, lascas) se espalham pelo chão livre: cogumelos, tufos e lascas na beira da floresta, pedrinhas perto das rochas, flores e tufos nas salas abertas, nunca nas praças das bases; não bloqueiam e não têm sombra. O chão mistura quatro gramas em manchas grandes, põe grama escura numa faixa em volta de floresta e rocha, chão de floresta sob as árvores, praça de pedra clara em volta do posto, terra pisada com palha em volta do forte e o caminho só na praça central.
- **Contorno das árvores:** o contorno marrom (N-02, N-03) ou verde (N-04, N-05, N-06) da borda vira `#2a1b2e`. A N-04 do lote 1 mudou por isso no PR do lote 2.
- **Ainda por código:** as sete unidades, o Forte dos lagartos, a Torre de vigia (e o fantasma dela), o posto ferido, a bandeira do posto e todos os efeitos. A folha do Operário (P-01) não entra: ela é referência de estilo para a folha final.
- **Lote 3 (próximo):** as seis folhas de personagem, com pedidos prontos em [assets/prompts/personagens.md](../../assets/prompts/personagens.md). Cada folha tem frente em 3/4 olhando para baixo e à direita e costas em 3/4 olhando para cima e à esquerda, como a P-01; como `Entity.face` espelha as duas vistas juntas, a vista de costas entra espelhada no jogo. A arma sai separada para girar no golpe, e a carga continua desenhada pelo jogo.
- **Espelho:** desenhar textura espelhada com `draw_texture_rect` (largura negativa ou transformação espelhada) sai como caixa branca no renderizador de compatibilidade; por isso todo sprite espelhado é `Sprite2D` com `flip_h`.

## Inventário do que ainda é gerado por código

Figuras 2D provisórias em `scripts/figure.gd` (polígonos com gradiente, contorno `#2a1b2e` de 3 px, cor do time na roupa), até chegar a arte pintada:

- **Construções:** Forte dos lagartos (paliçada de toras, salão, telhado vermelho, estandarte), Torre de vigia (pedra clara, telhado azul).
- **Personagens:** sete figuras chibi, descritas em [faccoes-e-personagens.md](faccoes-e-personagens.md); o Chefe é 1,3 vez maior.
- **Animação procedural:** balanço ao andar (o lagarto rebola), virar de lado e de costas conforme a direção, golpe de ferramenta ou arma, carga de madeira ou ouro, achatamento ao levar dano (também nos sprites), rachaduras em construção ferida, queda de árvore (o sprite tomba e encolhe), poeira, morte.
- **Efeitos:** flecha, magia do xamã, disparo da torre, marcador de ordem, fantasma da torre.
- **Ícone:** `icon.svg`.

## Origem

- Nenhum asset de terceiros. Nenhum personagem, nome ou marca de outro jogo.
- Arte gerada com IA para o projeto, pelas regras da ADR 0004: originais dos lotes 1 e 2 em `assets/originais/` e, do lote 3 em diante, no Drive do Pedro (`milkyway-2d/originais-arte`, [ADR 0006](../adr/0006-originais-de-arte-fora-do-git.md)); registro em `assets/ORIGEM.md`. Os lotes 1 e 2 foram feitos no Gemini (no lote 1, "banana3", como Pedro informou); o jogo é educativo e de uso pessoal, então a conferência de uso comercial não se aplica por ora.
- As imagens que Pedro mandou serviram de referência de estilo e classe e não estão no repositório.
- A arte pixel art do Phaser (PNGs do Drive e `assets/draw.py`) saiu do repositório; continua no histórico até o commit `abcb70a`.

## Como conferir

`tools/preview.sh` grava quadros sem tela em `build/preview/` (ver [OPERATIONS.md](../OPERATIONS.md)).

## Desempenho

- Árvores, tocos e rochas são cerca de 5 mil `Sprite2D` em blocos de 16 × 16 tiles; o Godot descarta o que está fora da tela. A taxa de quadros no celular ainda não foi medida (etapa 7 do plano).
- As texturas dos lotes 1 e 2 somam cerca de 3,4 MB em `assets/jogo/` (sprites sem perda, chão em WebP com perda depois de importado). O shader do chão lê 11 texturas, dentro do limite de 16 do WebGL 2.
- Os enfeites, cerca de 630 no mapa, são `Sprite2D` na camada plana de cada bloco, junto com as sombras.
- Sem luzes nem sombras de luz: a luz está pintada nos sprites e nos gradientes das figuras.
