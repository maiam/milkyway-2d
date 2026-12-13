# ADR 0004: Visual 2D isométrico com arte pintada

- **Status:** proposta (aguarda o sim do Pedro no merge deste PR)
- **Data:** 2026-12-13
- **Proposto por:** Claude, a pedido de Pedro
- **Substituiria, quando aceita:** o item 2 (cena 3D) e o item 6 (arte 100% procedural) da [ADR 0003](0003-implementacao-godot.md), e a direção "stylized 3D cartoon" da [ADR 0002](0002-migracao-para-godot-e-mundo-grande.md) no que toca à forma de desenhar

## Contexto

Em 2026-12-13 Pedro mandou três capturas de tela da loja do jogo Top Heroes e perguntou o que seria preciso para chegar a um visual como aquele. O visual de lá é 2D pintado à mão, em vista isométrica, com contorno grosso, personagens chibi, chão pintado com caminhos suaves e bosques densos. A resposta comparou dois caminhos (2D isométrico com sprites pintados, ou 3D modelado no Blender com shader cartoon) e Pedro escolheu: "Planejar em 2D".

As capturas servem só de referência de estilo. Não estão no repositório e nenhuma peça é traçada, recortada ou gerada a partir delas.

Hoje (commit `a87884e`) a simulação já roda num plano 2D em tiles (`Vector2`), e o 3D é só apresentação. Por isso a troca fica na camada de desenho.

## Decisão

1. **Apresentação 2D isométrica.** A cena 3D dá lugar a um mundo `Node2D` com projeção isométrica 2:1 (tile de 128 × 64 px). As regras, a grade de 96 × 96, a busca de caminho e `scripts/rules.gd` não mudam.
2. **Uma projeção só.** Um script novo (`scripts/iso.gd`) faz a conta tile ↔ tela. Tudo que desenha ou lê clique passa por ele.
3. **Mapa em `TileMapLayer`.** Uma camada para o chão (terrenos com transição automática) e outra para árvores, tocos, rochas, com Y-sort junto com unidades e construções.
4. **Estado separado da vista.** `Entity` vira estado puro; um `EntityView` 2D desenha sprite, sombra, anel e barra de vida.
5. **Arte em sprites.** Personagens pintados em partes e animados com `AnimationPlayer`, em duas vistas (frente e costas em 3/4) com espelho horizontal. Arte provisória nasce dos modelos procedurais atuais, fotografados por `tools/render_sprites.gd`, até a arte final chegar.
6. **Etapas com portão.** Sete etapas em PRs separados (ver [plans/visual-2d-isometrico.md](../plans/visual-2d-isometrico.md)). A etapa 2 é uma área pronta com a arte final, e a produção em massa só começa com a aprovação do Pedro.
7. **Sem duas apresentações.** A cena 3D sai no mesmo PR da etapa 1, como o Phaser saiu no PR #8.

## Pontos que dependem do Pedro

- Quem faz a arte final (Blender renderizado em sprites, artista contratado, pintar à mão, IA com limpeza).
- Se a regra "nada de asset de terceiros" continua, ou se pacotes e fontes com licença comercial registrada passam a valer.
- Se a tela continua horizontal ou passa a vertical como o Top Heroes.

## Consequências

- O visual fica mais perto do pedido e mais leve para a placa de vídeo; o peso passa para o download da arte (meta: abaixo de 10 MB além do motor).
- O jogo passa a depender de arte feita fora do código. Cada peça precisa de origem e licença registradas em [domains/arte-e-assets.md](../domains/arte-e-assets.md).
- `scripts/art.gd` e `shaders/` deixam de rodar no jogo e ficam só como fonte da arte provisória, até saírem.
- Câmera, entrada, efeitos, overlay e minimapa precisam ser reescritos para 2D; o teste de fumaça ganha checagens da projeção.

## Alternativas consideradas

- **3D modelado no Blender, dentro do jogo, com shader cartoon e contorno.** Aproveita a base 3D atual, mas cada personagem dá mais trabalho e fica mais longe do acabamento pintado. Pedro escolheu o 2D.
- **Manter a cena 3D com câmera ortográfica e sprites em `Sprite3D`.** Mistura os dois mundos e mantém o custo do 3D sem ganhar o acabamento 2D.
- **Pintar tudo quadro a quadro.** Mais fiel ao estilo, mas multiplica o trabalho por animação e por vista.
