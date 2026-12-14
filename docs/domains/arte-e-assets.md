# Domínio: arte e assets

> Fonte de verdade: `scripts/sprites.gd` (sprites pintados e pontos do pé), `assets/jogo/` (arte limpa), `tools/clean_art.py` (limpeza), `scripts/unit_look.gd` (unidades pintadas), `scripts/figure.gd` (forte e torre provisórios e a paleta da carga), `shaders/ground.gdshader`, `scripts/world_map.gd` (chão e blocos de sprites), `scripts/effects.gd`.
> Última revisão: 2026-12-14, no PR da praça do posto no celular, sobre o commit `77c91b2`.

## Direção

Pedido de Pedro (ADR 0002): "Supercell art style, stylized 3D cartoon, chunky vinyl toy proportions, exaggerated silhouettes, beveled edges, hand-painted gradients with soft matte PBR shading, clean outlines, vibrant high-contrast color palette, mobile game top-down readability."

Na cena 3D (até 2026-12-13) isso virou modelos procedurais com shader toon e contorno. Desde a [ADR 0007](../adr/0007-cena-2d-isometrica.md) o jogo é uma cena 2D isométrica: a direção vale para a arte pintada (sprites com contorno `#2a1b2e`, luz do alto à esquerda, paleta vibrante, leitura de cima) e para as figuras provisórias.

## 2D isométrico

Em 2026-12-13 Pedro pediu um plano para chegar a um visual 2D isométrico pintado, no estilo de jogos mobile como o Top Heroes (capturas só como referência, fora do repositório). O plano está na [ADR 0004](../adr/0004-visual-2d-isometrico.md), com guia de estilo e lista de peças em [plans/visual-2d-isometrico.md](../plans/visual-2d-isometrico.md). As regras de arte com IA valem desde o lote 1, e a cena `Node2D` da etapa 1 entrou com a [ADR 0007](../adr/0007-cena-2d-isometrica.md).

Os pedidos para a IA (estilo base, negativo, enquadramento por grupo e um pedido por peça, em seis lotes) estão em [`assets/prompts/`](../../assets/prompts/README.md). Cada peça gerada é registrada em [`assets/ORIGEM.md`](../../assets/ORIGEM.md). O lote 1 (11 peças) foi aprovado em 2026-12-13 e os originais estão em [`assets/originais/lote-1/`](../../assets/originais/README.md), sem mudança e fora do build (`.gdignore`). O que a revisão do lote 1 ensinou (contorno `#2a1b2e` uniforme, base plana, sem brilhos em estrela, fundo branco, imagem de referência por peça) já está nos pedidos, na seção "Lições do lote 1" de [`assets/prompts/README.md`](../../assets/prompts/README.md#lições-do-lote-1). O lote 2 (15 peças) foi aprovado em 2026-12-13; os originais estão em `assets/originais/lote-2/` e a versão limpa está no jogo (seção abaixo). O lote 3 (seis folhas de personagem) foi aprovado em 2026-12-13; os originais ficam no Drive do Pedro e a versão limpa está no jogo.

## Lotes 1, 2 e 3 no jogo

Por pedido do Pedro ("Colocar o Lote 1 no jogo"), dez peças do lote 1 entraram no jogo ainda na cena 3D ([ADR 0005](../adr/0005-lote-1-na-cena-3d.md), hoje substituída pela [ADR 0007](../adr/0007-cena-2d-isometrica.md)):

- **Como entram:** `tools/clean_art.py` lê os originais e grava `assets/jogo/lote-1/`. Sprites com fundo e marca-d'água removidos, contorno escuro trocado por `#2a1b2e` e uma borda externa de espessura fixa, no dobro do tamanho do zoom 1 (um tile tem 256 px de largura). Chão sem emenda, com a luz desigual corrigida. O ponto do pé de cada sprite fica em `Sprites.CATALOG`.
- **Onde aparecem:** pinheiro e copa redonda nas florestas, toco nas árvores cortadas, as duas rochas nas paredes de pedra, ouro nos veios, Posto do Alvorecer, grama e caminho no chão.
- **Como são desenhados:** um `Sprite2D` por árvore, toco ou rocha, em blocos de 16 × 16 tiles com ordenação por Y, metade do tamanho pintado no zoom 1 e mipmaps. Cada um ganha espelho (`flip_h`), tamanho e tom um pouco diferentes, e uma sombra oval desenhada numa camada plana do bloco, junto com os enfeites.
- **Lote 2 ("Colocar o Lote 2 no jogo"):** o mesmo script grava `assets/jogo/lote-2/`. As árvores sorteiam entre três pinheiros e entre três copas redondas, e as rochas entre quatro peças (N-08 a N-11), por tile e sempre igual para o mesmo mapa. O veio de ouro troca no lugar entre cheio, com pouco e vazio conforme o estoque. Dez enfeites da folha N-15 (flores, tufos, cogumelos, pedrinhas, lascas) se espalham pelo chão livre: cogumelos, tufos e lascas na beira da floresta, pedrinhas perto das rochas, flores e tufos nas salas abertas, nunca nas praças das bases; não bloqueiam e não têm sombra. O chão mistura quatro gramas em manchas grandes, põe grama escura numa faixa em volta de floresta e rocha, chão de floresta sob as árvores, praça de pedra clara em volta do posto, terra pisada com palha em volta do forte e o caminho só na praça central.
- **Contorno das árvores:** o contorno marrom (N-02, N-03) ou verde (N-04, N-05, N-06) da borda vira `#2a1b2e`. A N-04 do lote 1 mudou por isso no PR do lote 2.
- **Lote 3 ("Vamos colocar o lote 3 no jogo"):** as seis folhas de personagem e a do Operário (P-01) viram 14 sprites, `assets/jogo/lote-3/<nome>_frente.png` e `_costas.png` (o Operário em `jogo/lote-1/`). O script corta a folha nas duas vistas pela coluna vazia do meio, tira fundo, buracos e marca, refaz o contorno `#2a1b2e`, reduz a 15% (Chefe a 19,5%, 1,3 vez) e espelha as costas, que vêm olhando para cima e à esquerda, para olharem para cima e à direita como a frente. O pé fica no meio dos dois pés, logo acima da base. `UnitLook` (`scripts/unit_look.gd`) mostra a vista certa e vira as duas por `flip_h` conforme `Entity.face`; a arma não sai separada, e o golpe é o corpo se inclinando e avançando. A madeira ou o ouro carregado é desenhado por código nas costas, atrás do corpo de frente e na frente dele de costas.
- **Ainda por código:** o Forte dos lagartos, a Torre de vigia (e o fantasma dela), o posto ferido, a bandeira do posto, a carga das unidades e todos os efeitos.
- **Espelho:** desenhar textura espelhada com `draw_texture_rect` (largura negativa ou transformação espelhada) sai como caixa branca no renderizador de compatibilidade; por isso todo sprite espelhado é `Sprite2D` com `flip_h`.

## Inventário do que ainda é gerado por código

Figuras 2D provisórias em `scripts/figure.gd` (polígonos com gradiente, contorno `#2a1b2e` de 3 px), até chegar a arte pintada:

- **Construções:** Forte dos lagartos (paliçada de toras, salão, telhado vermelho, estandarte), Torre de vigia (pedra clara, telhado azul).
- **Carga:** madeira e ouro nas costas das unidades (`UnitLook`, com a paleta e o contorno de `Figure`).
- **Animação procedural:** balanço ao andar (o lagarto rebola), virar de lado e de costas conforme a direção, golpe com o corpo inteiro, achatamento ao levar dano (também nos sprites), rachaduras em construção ferida, queda de árvore (o sprite tomba e encolhe), poeira, morte.
- **Efeitos:** flecha, magia do xamã, disparo da torre, marcador de ordem, fantasma da torre.
- **Ícone:** `icon.svg`.

## Origem

- Nenhum asset de terceiros. Nenhum personagem, nome ou marca de outro jogo.
- Arte gerada com IA para o projeto, pelas regras da ADR 0004: originais dos lotes 1 e 2 em `assets/originais/` e, do lote 3 em diante, no Drive do Pedro (`milkyway-2d/originais-arte`, [ADR 0006](../adr/0006-originais-de-arte-fora-do-git.md)); registro em `assets/ORIGEM.md`. Os lotes 1, 2 e 3 foram feitos no Gemini (no lote 1, "banana3", como Pedro informou); o jogo é educativo e de uso pessoal, então a conferência de uso comercial não se aplica por ora.
- As imagens que Pedro mandou serviram de referência de estilo e classe e não estão no repositório.
- A arte pixel art do Phaser (PNGs do Drive e `assets/draw.py`) saiu do repositório; continua no histórico até o commit `abcb70a`.

## Como conferir

`tools/preview.sh` grava quadros sem tela em `build/preview/` (ver [OPERATIONS.md](../OPERATIONS.md)).

## Desempenho

- Árvores, tocos e rochas são cerca de 5 mil `Sprite2D` em blocos de 16 × 16 tiles; o Godot descarta o que está fora da tela. A taxa de quadros no celular ainda não foi medida (etapa 7 do plano).
- As 14 vistas de personagem (lote 3 e Operário) somam cerca de 0,9 MB. As texturas dos lotes 1 e 2 somam cerca de 3,4 MB em `assets/jogo/` (sprites sem perda, chão em WebP com perda depois de importado). O shader do chão lê as nove texturas pintadas como um só `Texture2DArray` mais as duas imagens de terreno (3 texturas próprias). Um shader 2D do Godot no celular só tem 7 texturas próprias livres: com 11 a praça do posto ficava lilás no iPhone (corrigido em 2026-12-14).
- Os enfeites, cerca de 630 no mapa, são `Sprite2D` na camada plana de cada bloco, junto com as sombras.
- Sem luzes nem sombras de luz: a luz está pintada nos sprites e nos gradientes das figuras.
