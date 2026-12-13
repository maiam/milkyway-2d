# ADR 0004: Visual 2D isométrico com arte pintada

- **Status:** parcialmente aceita. A arte gerada com IA e limpa (seção "Arte gerada com IA" e a regra de licença) está em uso desde o lote 1, por escolha do Pedro. A troca da cena 3D por um mundo `Node2D` (itens 1 a 7 da decisão e as etapas do plano) continua proposta: a [ADR 0005](0005-lote-1-na-cena-3d.md) pôs os lotes 1 e 2 na cena 3D antes dela.
- **Revisão do status:** 2026-12-13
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

## Escolhas do Pedro

- **Arte final: gerada com IA e limpa à mão.** Pedro escolheu "IA com limpeza" em 2026-12-13, entre Blender renderizado, artista contratado, pintar à mão e IA com limpeza. Como isso funciona está em "Arte gerada com IA" abaixo.
- **Padrões até ele dizer outra coisa:** fontes com licença aberta podem entrar, registradas; o resto da arte é feito para o projeto (incluindo o que for gerado com IA pelas regras abaixo), sem pacotes de assets de terceiros. A tela continua horizontal.

## Arte gerada com IA

### Como manter o mesmo personagem em todas as vistas e quadros

1. **Base do próprio projeto.** Os sprites provisórios da etapa 1, renderizados dos modelos procedurais, servem de base de pose, ângulo e silhueta para cada geração. Assim as duas vistas já nascem no mesmo ângulo e proporção.
2. **Folha do personagem primeiro.** Para cada personagem, gerar e aprovar uma folha com frente e costas em 3/4 antes de qualquer outra peça. Essa folha vira a imagem de referência de todas as gerações seguintes daquele personagem.
3. **Pedido fixo.** Um modelo de pedido (prompt) por grupo de peças, guardado em `assets/prompts/`, com a descrição do guia de estilo; só muda a parte que descreve a peça. Quando a ferramenta permitir, semente fixa.
4. **Animação no Godot, não na IA.** A IA gera só as duas vistas paradas. A limpeza separa as partes (cabeça, tronco, braços, pernas, ferramenta) e pinta o que fica escondido nas juntas; o movimento é feito com `AnimationPlayer`. Nenhum quadro de animação é gerado um a um.
5. **Limpeza padronizada.** Contorno refeito na cor `#2a1b2e` e na espessura do guia; cores reduzidas à paleta do jogo por um script (`tools/palette_lock`); fundo removido; ponto de apoio no pé.
6. **Tiles do chão.** A IA dá a textura; o encaixe sem emenda e o recorte em losango são feitos à mão ou por script, porque a IA erra a repetição.

### Regra de licença das ferramentas de IA

- Ferramenta: o Gemini, escolhido pelo Pedro, nos lotes 1 e 2. O jogo é educativo e de uso pessoal, sem fins comerciais (decisão do Pedro em 2026-12-13), então os termos de uso comercial não precisam ser conferidos. Se o jogo passar a ter fins comerciais, conferir antes se os termos da ferramenta permitem esse uso e deixam o resultado com quem gerou.
- Entradas permitidas: arte do próprio projeto (renders, rascunhos, folhas aprovadas) e descrições em texto. Nunca usar imagens de terceiros como entrada ou referência, inclusive as capturas do Top Heroes.
- Nunca citar nos pedidos nome de outro jogo, estúdio, personagem ou artista.
- Cada peça final tem registro em `assets/ORIGEM.md`: ferramenta e modelo, data, plano usado, pedido, imagens de entrada e o que foi refeito na limpeza.
- Em alguns países, imagem feita só por IA pode não ter proteção de direito autoral. A limpeza à mão e o registro ajudam a mostrar a autoria, mas não substituem orientação jurídica se o jogo for vendido.

## Consequências

- O visual fica mais perto do pedido e mais leve para a placa de vídeo; o peso passa para o download da arte (meta: abaixo de 10 MB além do motor).
- O jogo passa a depender de arte feita fora do código. Cada peça precisa de origem e licença registradas em `assets/ORIGEM.md` e resumidas em [domains/arte-e-assets.md](../domains/arte-e-assets.md).
- A regra de arte em `CLAUDE.md` e `docs/CONVENTIONS.md` passou a ser: arte feita para o projeto, à mão ou com IA pelas regras acima, e fontes com licença aberta registradas (feito no PR #14).
- Uma assinatura de ferramenta de IA pode ter custo; a escolha da ferramenta e do plano é do Pedro.
- `scripts/art.gd` e `shaders/` deixam de rodar no jogo e ficam só como fonte da arte provisória, até saírem.
- Câmera, entrada, efeitos, overlay e minimapa precisam ser reescritos para 2D; o teste de fumaça ganha checagens da projeção.

## Alternativas consideradas

- **Para a arte final: Blender renderizado em sprites, artista contratado ou pintura à mão.** Pedro preferiu IA com limpeza.
- **3D modelado no Blender, dentro do jogo, com shader cartoon e contorno.** Aproveita a base 3D atual, mas cada personagem dá mais trabalho e fica mais longe do acabamento pintado. Pedro escolheu o 2D.
- **Manter a cena 3D com câmera ortográfica e sprites em `Sprite3D`.** Mistura os dois mundos e mantém o custo do 3D sem ganhar o acabamento 2D.
- **Pintar tudo quadro a quadro.** Mais fiel ao estilo, mas multiplica o trabalho por animação e por vista.
