# Domínio: arte e assets

> Fonte de verdade: `scripts/art.gd` (paleta, modelos, materiais), `shaders/`, `scripts/world_map.gd` (chão e MultiMesh), `scripts/effects.gd`.
> Última revisão: 2026-12-13, sobre o commit `9967d28` e o lote 1 de arte.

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

Em 2026-12-13 Pedro pediu um plano para chegar a um visual 2D isométrico pintado, no estilo de jogos mobile como o Top Heroes (capturas só como referência, fora do repositório). A proposta está na [ADR 0004](../adr/0004-visual-2d-isometrico.md), com guia de estilo e lista de peças em [plans/visual-2d-isometrico.md](../plans/visual-2d-isometrico.md). Enquanto ela não for aceita e implementada, a arte do jogo continua a descrita abaixo.

Os pedidos para a IA (estilo base, negativo, enquadramento por grupo e um pedido por peça, em seis lotes) estão em [`assets/prompts/`](../../assets/prompts/README.md). Cada peça gerada é registrada em [`assets/ORIGEM.md`](../../assets/ORIGEM.md). O lote 1 (11 peças) foi aprovado em 2026-12-13 e os originais estão em [`assets/originais/lote-1/`](../../assets/originais/README.md), sem limpeza e fora do build (`.gdignore`). Nenhuma peça 2D está no jogo ainda.

## Inventário (tudo gerado por código)

- **Natureza:** árvore em duas espécies (copa redonda e pinheiro), toco, rocha em três variações, veio de ouro com estados cheio, pouco e vazio.
- **Construções:** Posto do Alvorecer (telhados azuis), Forte dos lagartos (paliçada, telhado vermelho, caveira de osso), Torre de vigia.
- **Personagens:** sete modelos, descritos em [faccoes-e-personagens.md](faccoes-e-personagens.md).
- **Animação procedural:** balanço ao andar (o lagarto rebola), golpe de ferramenta ou arma, achatamento ao levar dano, telhado inclinado em construção ferida, queda de árvore, poeira, morte.
- **Efeitos:** flecha, magia do xamã, disparo da torre, marcador de ordem, fantasma da torre.
- **Ícone:** `icon.svg`.

## Origem

- Nenhum asset de terceiros. Nenhum personagem, nome ou marca de outro jogo.
- Arte gerada com IA para o projeto, pelas regras da ADR 0004: originais em `assets/originais/`, registro em `assets/ORIGEM.md`. O lote 1 foi feito no Gemini ("banana3", como Pedro informou); termos de uso comercial ainda a conferir.
- As imagens que Pedro mandou serviram de referência de estilo e classe e não estão no repositório.
- A arte pixel art do Phaser (PNGs do Drive e `assets/draw.py`) saiu do repositório; continua no histórico até o commit `abcb70a`.

## Como conferir

`tools/preview.sh` grava quadros sem tela em `build/preview/` (ver [OPERATIONS.md](../OPERATIONS.md)).

## Desempenho

- Árvores e rochas usam MultiMesh por pedaço de 16 × 16 tiles, com cor por instância.
- Sem luzes dinâmicas nem sombras de luz: o shader toon calcula a luz a partir de uma direção fixa.
