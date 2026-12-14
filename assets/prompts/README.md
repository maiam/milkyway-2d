# Pedidos de arte para IA

> Documento vivo. Regras na [ADR 0004](../../docs/adr/0004-visual-2d-isometrico.md#arte-gerada-com-ia) e guia de estilo em [plans/visual-2d-isometrico.md](../../docs/plans/visual-2d-isometrico.md).
> Última revisão: 2026-12-14, sobre o commit `850374c` (pedidos de personagem revistos antes do lote 3; lote 2 já no jogo).

Cada pedido = **estilo base** + **enquadramento do grupo** + **assunto da peça**, nessa ordem, com o **negativo** no campo próprio da ferramenta. Os pedidos ficam em inglês porque as ferramentas de imagem respondem melhor assim; o resto fica em português.

| Arquivo | Grupo |
| --- | --- |
| [personagens.md](personagens.md) | Folhas de personagem (frente e costas em 3/4) |
| [natureza.md](natureza.md) | Árvores, toco, rochas, ouro, enfeites |
| [chao.md](chao.md) | Texturas do chão |
| [construcoes.md](construcoes.md) | Posto, Forte, Torre e seus estados |
| [efeitos-e-interface.md](efeitos-e-interface.md) | Projéteis, efeitos, ícones e peças do HUD |

Registro de cada peça gerada: [../ORIGEM.md](../ORIGEM.md).

## Estilo base

Igual em todas as peças. Não mude a redação de uma peça para outra: é ela que mantém o conjunto coerente.

```text
Hand-painted 2D game art for a top-down isometric mobile strategy game. Stylized cartoon look with chunky vinyl toy proportions, exaggerated readable silhouettes, beveled rounded edges, hand-painted gradients with soft matte shading, thick uniform dark plum outline (#2a1b2e) on every outer edge, thinner inner lines in the same dark plum, vibrant high-contrast color palette. Light comes from the top left: one soft light band and one cool purple-tinted shadow band on every shape. Soft painted highlights only, no star or sparkle shapes. Crisp and readable at small size on a phone screen.
```

Desde o lote 2 o estilo base pede o contorno escuro uniforme com a cor `#2a1b2e` escrita e proíbe brilhos em forma de estrela, pelas lições do lote 1 (abaixo). A direção que Pedro escreveu na ADR 0002 começava por "Supercell art style". O pedido não cita o estúdio porque a ADR 0004 proíbe citar outro jogo, estúdio, personagem ou artista; as outras partes da frase dele estão no texto acima.

## Negativo

```text
photorealistic, realistic proportions, anime, manga, pixel art, voxel, low poly, 3D render, glossy plastic, heavy specular highlights, noisy texture, film grain, blurry, motion blur, depth of field, text, letters, numbers, labels, watermark, signature, logo, user interface, frame, border, extra limbs, extra fingers, cropped, cut off, perspective distortion, fisheye, sparkles, star shapes, twinkles, lens flare, glow, brown outlines, colored outlines, thin outlines
```

## Sintaxe por tipo de ferramenta

| Tipo | Negativo | Proporção e semente | Imagem de referência |
| --- | --- | --- | --- |
| Com campo de negativo (interfaces de modelos abertos) | Cole no campo de negativo | Campos próprios; anote a semente | Imagem para imagem ou adaptador de referência, força média |
| Por parâmetros no fim do texto | `--no` seguido das palavras, separadas por vírgula | `--ar 3:2`, `--seed 1234` | Parâmetro de referência de imagem da versão em uso |
| Por conversa (gera imagem num chat) | Não tem campo: termine o pedido com `Avoid: ` e o negativo | Peça a proporção em palavras ("wide 3:2 image") | Anexe a imagem aprovada e diga "same style as the attached image" |

Fundo: se a ferramenta tiver opção de fundo transparente, use. Se não, o enquadramento pede fundo branco liso (efeitos: fundo preto), que sai na limpeza. No lote 1 o Gemini entregou fundo branco limpo quando pedido e cinza com textura quando não; branco saiu melhor na limpeza.

No Gemini, que gera por conversa: cole o pedido montado (estilo base, enquadramento, assunto, linha de referência e `Avoid:` com o negativo) e anexe a imagem de referência indicada na peça. Abra uma conversa nova por peça (lição do lote 2: na mesma conversa, a peça seguinte copia detalhes da anterior); o estilo se mantém pela imagem anexada.

## Como manter tudo coerente

1. **Folha primeiro.** Cada personagem começa pela folha com frente e costas. Só depois de Pedro aprovar a folha ela é limpa e recortada.
2. **A primeira peça aprovada vira referência.** A folha do Operário aprovada entra como imagem de estilo das outras folhas, e a do Guerreiro lagarto, das outras folhas de lagarto; a primeira árvore aprovada, das outras peças de natureza; o Posto aprovado, das outras construções. Só entram como referência imagens do próprio projeto.
3. **Estados a partir do aprovado.** Construção ferida e em ruínas sai da imagem inteira aprovada, por imagem para imagem, nunca do zero.
4. **Mesma semente e proporção** dentro de um grupo, quando a ferramenta deixar. Anote a semente no registro.
5. **Quatro tentativas, uma escolhida.** Gere algumas opções e escolha a que mais segue o guia; não misture partes de tentativas diferentes sem anotar.
6. **Arte provisória como base de pose.** Quando a etapa 1 existir, os sprites renderizados por `tools/render_sprites.gd` podem entrar como imagem de pose e ângulo. Até lá, o pedido só de texto já serve.
7. **Nunca como entrada:** capturas de outros jogos e imagens de referência de terceiros, inclusive as que Pedro mandou no chat.

## Lições do lote 1

O que a revisão das peças do lote 1 ensinou, já aplicado nos textos deste diretório:

| O que aconteceu | O que o pedido passou a dizer |
| --- | --- |
| A cor e a espessura do contorno variaram; as construções vieram mais finas e as pepitas de ouro com contorno marrom | Estilo base: `thick uniform dark plum outline (#2a1b2e) on every outer edge`; negativo com `brown outlines, colored outlines, thin outlines` |
| A Rocha 1 saiu com o fundo arredondado e parece flutuar | Enquadramento da natureza: base plana apoiada no chão |
| Brilhos em estrela nas pepitas se confundem com a marca-d'água da ferramenta | Estilo base: só realces pintados, sem estrelas; N-12 sem `sparkle glints` |
| Fundo cinza com textura e marca-d'água dão mais limpeza | Fundo branco liso; negativo já tinha `watermark` |
| A pedra quente do primeiro ouro destoou das rochas | Pedra sempre cinza-azulada fria, igual às rochas (N-12 reescrita como a 2ª versão aprovada) |
| A base de pedra em losango do Posto mostrou bem a área ocupada; a bandeira sumiu | Enquadramento das construções: base em losango que casa com tiles inteiros; bandeira à parte, como sprite animado |
| Tufos de grama em fileiras denunciam a repetição | Gramas: tufos espalhados ao acaso |
| As unidades ficaram pequenas perto do Posto no jogo | O tamanho das unidades se resolve no jogo; os pedidos dizem a escala pela área em tiles |

## Lições do lote 2

| O que aconteceu | O que o pedido passou a dizer |
| --- | --- |
| A C-06 saiu com o mesmo desenho de manchas da C-09 (provável conversa do Gemini reaproveitada); a C-03 e a C-04, em conversas novas, saíram diferentes entre si | Uma conversa nova do Gemini por peça, com a referência anexada |
| Troncos (N-02, N-03) e copas (N-05, N-06) vieram com contorno marrom ou verde, apesar do `#2a1b2e` no pedido | O script de limpeza troca o contorno; nos personagens, a linha de referência pede para não copiar a cor do contorno da P-01 |
| A estrela de canto da ferramenta veio em quase todas as peças | Sai na limpeza; não é falha do pedido |

## Tamanhos

A IA não acerta o tamanho em pixels: gere grande e reduza na limpeza.

| Peça | Gerar em | Tamanho final no jogo | Ponto de apoio |
| --- | --- | --- | --- |
| Folha de personagem | 3:2, cerca de 1536 × 1024 | Quadro de 128 × 128 por vista, personagem com 70 a 90 px de altura (Chefe 1,3 vez) | Entre os pés |
| Textura de chão | 1:1, cerca de 1024 × 1024 | Losango de 128 × 64 (pintado a 256 × 128) | Centro do losango |
| Árvore | 2:3, cerca de 1024 × 1536 | 128 de largura, até cerca de 200 de altura | Base do tronco |
| Rocha, toco, monte de rochas | 1:1 | 128 × 128 | Centro da base |
| Veio de ouro, Torre (2 × 2 tiles) | 1:1 (Torre 4:5) | 256 de largura | Canto da frente da área |
| Posto, Forte (3 × 3 tiles) | 1:1 | 384 de largura | Canto da frente da área |
| Enfeites | 3:2, uma folha com todos | 32 a 64 px cada | Centro da base |
| Efeitos | 1:1 | 32 a 64 px | Centro |
| Ícones e HUD | 1:1 | Ícone 64 × 64; molduras e botões em 9 partes | Não se aplica |

## Ordem de produção

A ordem dentro do lote 2 começou pelo que o jogo imitava com outras peças (ouro pela metade e vazio), depois o que forma o labirinto (árvores e rochas), depois o chão e por fim os enfeites. O lote 3 começa pelo humano mais simples e pelo Guerreiro antes dos outros lagartos; a ordem e o porquê estão em [personagens.md](personagens.md#peças).

| Lote | Para quê | Peças |
| --- | --- | --- |
| 1 | Fatia de estilo (etapa 2, portão), feito | P-01 Operário, C-01 grama, C-05 caminho, N-01 pinheiro, N-04 copa redonda, N-07 toco, N-08 rocha, N-12 ouro cheio, E-01 Posto; adiantadas C-02 e N-09 |
| 2 | Terreno e natureza (etapa 3), feito | N-13, N-14, N-02, N-03, N-05, N-06, N-10, N-11, C-09, C-06, C-07, C-08, C-03, C-04, N-15 enfeites (C-02 e N-09 já vieram no lote 1) |
| 3 | Personagens (etapa 4), próximo | P-03, P-02, P-05, P-04, P-06, P-07, nessa ordem; originais no Drive ([ADR 0006](../../docs/adr/0006-originais-de-arte-fora-do-git.md)) |
| 4 | Construções (etapa 5) | E-02 a E-09 |
| 5 | Acabamento (etapa 6) | X-01 a X-05 |
| 6 | Interface (etapa 7) | I-01 a I-06 |

Ficam fora da IA, feitos no Godot ou por script: transições entre terrenos, fantasma da torre, anel de seleção, sombra no chão, marcador de ordem, números de dano e a fonte (uma fonte com licença aberta, registrada). Os retratos das cartas do HUD saem recortados das folhas aprovadas. O herói humano, par do Chefe, espera Pedro decidir como ele é.

## Limpeza de cada peça

1. **Conferir antes de limpar:** sem texto, marca d'água, assinatura ou logotipo; nada que lembre personagem de outro jogo; mesma vista, proporção e roupa da folha aprovada.
2. **Fundo:** remover e salvar em PNG transparente.
3. **Personagens:** separar cabeça, tronco, braços, pernas, rabo e ferramenta em camadas e pintar o que fica escondido nas juntas.
4. **Contorno:** refazer em `#2a1b2e`, na resolução final: 3 a 4 px nas unidades, 4 a 6 px nas construções, linhas internas mais finas.
5. **Cores:** reduzir à paleta do jogo (o guia de estilo do [plano](../../docs/plans/visual-2d-isometrico.md); as figuras provisórias usam `Figure.P` em `scripts/figure.gd`). O script `tools/palette_lock` previsto no plano ainda não existe; até ele existir, à mão.
6. **Tamanho e apoio:** reduzir ao tamanho final da tabela acima e marcar o ponto de apoio.
7. **Chão:** emenda sem costura testada em 3 × 3, depois losango de 128 × 64.
8. **Registro:** uma linha em [../ORIGEM.md](../ORIGEM.md) antes de a peça entrar no jogo.
