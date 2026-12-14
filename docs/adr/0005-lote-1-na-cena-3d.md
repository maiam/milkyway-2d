# ADR 0005: Lote 1 no jogo com câmera isométrica na cena 3D (passo intermediário)

- **Status:** substituída pela [ADR 0007](0007-cena-2d-isometrica.md) (cena 2D isométrica). Foi aceita quando Pedro aprovou o merge do PR #14, commit `dde7dd1`, em 2026-12-13.
- **Data:** 2026-12-13
- **Relação:** passo antes da etapa 1 da [ADR 0004](0004-visual-2d-isometrico.md). Contraria por um tempo os itens 1 e 7 dela e a alternativa que ela descartou ("cena 3D com câmera ortográfica e sprites"). Não substitui a ADR 0004.

## Contexto

Em 2026-12-13 Pedro pediu "Colocar o Lote 1 no jogo". O lote 1 tem 11 peças aprovadas: duas gramas, caminho, pinheiro, copa redonda, toco, duas rochas, ouro cheio, Posto do Alvorecer e a folha do Operário.

A ADR 0004 prevê trocar a cena 3D por um mundo `Node2D` (etapa 1) antes de a arte final entrar, e tirar o 3D no mesmo PR. Só que hoje existe arte pintada para o cenário e para uma construção, e nenhuma para as sete unidades, o forte e a torre. Uma cena `Node2D` agora teria de desenhar quase tudo com sprites provisórios fotografados do 3D, e a etapa 1 inteira (câmera, entrada, efeitos, overlay, minimapa, `EntityView`) entraria junto com a arte. Isso atrasa ver a arte no jogo, que é o que Pedro pediu.

## Decisão

1. **Câmera isométrica 2:1 na cena 3D atual.** `RtsCamera` passa a ser ortográfica, inclinada 30° e girada 45°. Um tile do mapa vira o losango de 128 × 64 px do plano no zoom 1, a mesma conta de `scripts/iso.gd`, que a ADR 0004 já previa.
2. **Cenário e posto em sprites.** Árvores, tocos, rochas, ouro e o Posto do Alvorecer são quadros virados para a câmera (`scripts/sprites.gd`, `shaders/sprite.gdshader`), em MultiMesh por pedaço do mapa. O ponto do pé de cada sprite fica na posição do mapa. Como os quadros ficam de frente para a câmera, o buffer de profundidade ordena pelo pé, como a ordem de pintura do plano.
3. **Chão pintado.** Um plano com as texturas de grama e caminho, misturadas por um mapa de terrenos (uma imagem de 96 × 96) com ruído. Sem peças de transição, como o plano já dizia. O plano fica 4 unidades abaixo de y = 0 e o shader desloca a textura de volta, para que as raízes e a base de pedra do posto, pintadas abaixo do pé, não sejam cortadas pelo chão.
4. **O resto continua 3D procedural.** Unidades, Forte dos lagartos, Torre de vigia, efeitos, anéis e barras. A luz do shader toon passa a vir do alto à esquerda da tela, como no guia de estilo.
5. **Limpeza por script.** `tools/clean_art.py` gera `assets/jogo/lote-1/` a partir dos originais (que não mudam): fundo e marca-d'água fora, contorno trocado por `#2a1b2e` com borda externa de espessura fixa, recorte, tamanho no dobro do zoom 1, chão sem emenda.
6. **A etapa 1 continua de pé.** `scripts/iso.gd` e os sprites limpos servem à cena `Node2D` quando ela vier. Esta ADR caduca quando a etapa 1 tirar a cena 3D.

## Consequências

- Pedro vê o lote 1 no jogo já, com a jogabilidade igual (o teste de fumaça passa e ganhou três checagens da vista isométrica).
- Mistura de estilos: unidades e forte em 3D cartoon ao lado de cenário pintado. Fica assim até chegarem as folhas das unidades.
- O build cresce cerca de 1,5 MB (texturas importadas). Os originais continuam fora do build.
- A ADR 0004 fica com dois itens contrariados por um tempo (1 e 7). Se Pedro preferir fazer a etapa 1 antes, este PR pode ficar sem merge.
- O clique em construções e minas também acerta a parte de cima do sprite (`PlayerInput.pick_point`), porque na vista isométrica elas ficam de pé acima do próprio terreno.

## Alternativas consideradas

- **Fazer a etapa 1 inteira agora (`Node2D`).** É o destino, mas junta uma reescrita grande ao pedido de ver a arte, e a maior parte do que aparece na tela ainda seria provisório.
- **Usar `Sprite3D` por árvore.** Mais simples, mas são mais de 3 mil objetos; MultiMesh por pedaço mantém o custo baixo no celular.
- **Usar só transparência (sem corte de alfa).** Bordas mais suaves, mas a ordem entre sprites, sombras e unidades fica errada em vários casos. O corte de alfa com mipmaps que preservam a cobertura deixou o contorno limpo.
