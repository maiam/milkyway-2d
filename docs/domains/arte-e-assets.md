# Domínio: arte e assets

> Fonte de verdade: `scripts/sprites.gd` (sprites pintados e pontos do pé), `assets/jogo/` (arte limpa), `tools/clean_art.py` (limpeza), `scripts/art.gd` (paleta e modelos procedurais), `shaders/`, `scripts/world_map.gd` (chão e MultiMesh), `scripts/effects.gd`.
> Última revisão: 2026-12-13, sobre o commit `5291d7c` (originais do lote 2).

## Direção

Pedido de Pedro (ADR 0002): "Supercell art style, stylized 3D cartoon, chunky vinyl toy proportions, exaggerated silhouettes, beveled edges, hand-painted gradients with soft matte PBR shading, clean outlines, vibrant high-contrast color palette, mobile game top-down readability."

Como foi traduzido:

| Pedido | Implementação |
| --- | --- |
| Cartoon 3D, proporções de brinquedo | Cabeças grandes, corpos curtos, mãos e pés arredondados; unidades com escala 1,18 (Chefe 1,4) |
| Silhuetas exageradas | Chapéus, capacetes, máscaras, cocares e armas grandes |
| Cantos chanfrados | Caixas arredondadas (superelipsoide) em vez de cubos |
| Gradientes pintados à mão | Cor por vértice com gradiente vertical em cada peça; ruído suave no chão |
| Sombreamento fosco | Shader toon: faixa de luz macia, sombra puxada para o frio, brilho de aro |
| Contorno limpo | Casco invertido escuro em cada modelo |
| Paleta vibrante | `Art.P`: grama verde-limão, troncos quentes, rochas cinza-azuladas, ouro amarelo forte; azul para humanos, vermelho para lagartos |
| Leitura de cima | Câmera a 50°, sombras redondas no chão, anel de seleção colorido, barras de vida |

## Direção proposta: 2D isométrico

Em 2026-12-13 Pedro pediu um plano para chegar a um visual 2D isométrico pintado, no estilo de jogos mobile como o Top Heroes (capturas só como referência, fora do repositório). O plano está na [ADR 0004](../adr/0004-visual-2d-isometrico.md), com guia de estilo e lista de peças em [plans/visual-2d-isometrico.md](../plans/visual-2d-isometrico.md). As regras de arte com IA dela valem desde o lote 1; a troca da cena 3D por `Node2D` continua em decisão, e a arte do jogo é a descrita abaixo.

Os pedidos para a IA (estilo base, negativo, enquadramento por grupo e um pedido por peça, em seis lotes) estão em [`assets/prompts/`](../../assets/prompts/README.md). Cada peça gerada é registrada em [`assets/ORIGEM.md`](../../assets/ORIGEM.md). O lote 1 (11 peças) foi aprovado em 2026-12-13 e os originais estão em [`assets/originais/lote-1/`](../../assets/originais/README.md), sem mudança e fora do build (`.gdignore`). O que a revisão do lote 1 ensinou (contorno `#2a1b2e` uniforme, base plana, sem brilhos em estrela, fundo branco, imagem de referência por peça) já está nos pedidos, na seção "Lições do lote 1" de [`assets/prompts/README.md`](../../assets/prompts/README.md#lições-do-lote-1). O lote 2 (15 peças) foi aprovado em 2026-12-13 e os originais estão em `assets/originais/lote-2/`, ainda sem limpeza e fora do jogo; o que cada peça precisa está em "Pendências de limpeza do lote 2" no `ORIGEM.md`.

## Lote 1 no jogo (passo intermediário)

Por pedido do Pedro ("Colocar o Lote 1 no jogo"), dez peças do lote 1 já estão no jogo, antes da etapa 1 da ADR 0004 ([ADR 0005](../adr/0005-lote-1-na-cena-3d.md)):

- **Como entram:** `tools/clean_art.py` lê os originais e grava `assets/jogo/lote-1/`. Sprites com fundo e marca-d'água removidos, contorno escuro trocado por `#2a1b2e` e uma borda externa de espessura fixa, no dobro do tamanho do zoom 1 (um tile tem 256 px de largura). Chão sem emenda, com a luz desigual corrigida. O ponto do pé de cada sprite fica em `Sprites.CATALOG`.
- **Onde aparecem:** pinheiro e copa redonda nas florestas, toco nas árvores cortadas, as duas rochas nas paredes de pedra, ouro nos veios, Posto do Alvorecer no lugar do modelo 3D, grama e caminho no chão.
- **Como são desenhados:** quadros virados para a câmera isométrica, com corte de alfa e mipmaps que preservam a cobertura, em MultiMesh por pedaço de 16 × 16 tiles. Cada árvore ou rocha ganha espelho, tamanho e tom um pouco diferentes, e uma sombra oval no chão.
- **Ainda procedural:** as sete unidades, o Forte dos lagartos, a Torre de vigia (e o fantasma dela), os estados "pouco" e "vazio" do ouro (o ouro menor e espelhado, e a Rocha 2 maior), o posto ferido, a bandeira do posto e todos os efeitos. A folha do Operário (P-01) não entra: ela é referência de estilo para a folha final.
- **Luz:** o shader toon dos modelos 3D passou a receber luz do alto à esquerda da tela, como os sprites.

## Inventário do que ainda é gerado por código

- **Construções:** Forte dos lagartos (paliçada, telhado vermelho, caveira de osso), Torre de vigia.
- **Personagens:** sete modelos, descritos em [faccoes-e-personagens.md](faccoes-e-personagens.md).
- **Animação procedural:** balanço ao andar (o lagarto rebola), golpe de ferramenta ou arma, achatamento ao levar dano (também nos sprites), telhado inclinado em construção 3D ferida, queda de árvore (o sprite tomba no plano da tela), poeira, morte.
- **Efeitos:** flecha, magia do xamã, disparo da torre, marcador de ordem, fantasma da torre.
- **Ícone:** `icon.svg`.

## Origem

- Nenhum asset de terceiros. Nenhum personagem, nome ou marca de outro jogo.
- Arte gerada com IA para o projeto, pelas regras da ADR 0004: originais em `assets/originais/`, registro em `assets/ORIGEM.md`. Os lotes 1 e 2 foram feitos no Gemini (no lote 1, "banana3", como Pedro informou); o jogo é educativo e de uso pessoal, então a conferência de uso comercial não se aplica por ora.
- As imagens que Pedro mandou serviram de referência de estilo e classe e não estão no repositório.
- A arte pixel art do Phaser (PNGs do Drive e `assets/draw.py`) saiu do repositório; continua no histórico até o commit `abcb70a`.

## Como conferir

`tools/preview.sh` grava quadros sem tela em `build/preview/` (ver [OPERATIONS.md](../OPERATIONS.md)).

## Desempenho

- Árvores, tocos e rochas usam MultiMesh de sprites por pedaço de 16 × 16 tiles, com cor por instância, e um MultiMesh de sombras.
- As texturas do lote 1 somam cerca de 1,5 MB importadas (sprites sem perda, chão em WebP com perda).
- Sem luzes dinâmicas nem sombras de luz: o shader toon calcula a luz a partir de uma direção fixa.
