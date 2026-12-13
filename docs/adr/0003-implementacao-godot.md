# ADR 0003: Como a migração para Godot foi implementada

- **Status:** aceita
- **Data:** 2026-12-13
- **Decidido por:** Claude, na implementação da [ADR 0002](0002-migracao-para-godot-e-mundo-grande.md), aprovada por Pedro no merge do PR #8
- **Resolve:** os "Pontos a definir na implementação" da ADR 0002

## Contexto

A ADR 0002 decidiu o rumo (Godot na web, mapa grande em labirinto, arte cartoon 3D) e deixou pontos técnicos em aberto. Depois disso Pedro pediu heróis no estilo das referências que mandou, com humanos contra homens-lagarto nesta primeira fase ([domains/faccoes-e-personagens.md](../domains/faccoes-e-personagens.md)).

## Decisões

1. **Godot 4.8-stable, GDScript.** O export Web do Godot 4 não roda C#. GDScript com tipos explícitos (o 4.8 trata variável inferida de `Variant` como erro).
2. **Cena 3D de verdade, renderizador Compatibility (WebGL 2).** Câmera inclinada (50°) e perspectiva. A lógica do jogo roda num plano 2D (x, z) em unidades de tile; o 3D é só apresentação.
3. **Export Web sem threads** (`variant/thread_support=false`). Não precisa de cabeçalhos COOP/COEP, então funciona em qualquer hospedagem estática, inclusive GitHub Pages e itch.io.
4. **Mapa gerado por código, determinístico.** 96 × 96 tiles, gerado a partir de uma semente (`Rules.MAP_SEED`): labirinto de salas de 8 × 8 tiles, com conexões extras para haver mais de um caminho, paredes de floresta ou rocha (por ruído), 11 veios de ouro e bases nos cantos opostos. Mesma semente, mesmo mapa. Não há editor de mapa nesta fase.
5. **Busca de caminho e colisão próprias.** `AStarGrid2D` (8 direções, sem cortar quinas) sobre a grade, caminho suavizado, colisão de círculo contra tiles bloqueados e separação entre unidades. Não usa NavigationServer nem física, para manter o custo baixo no navegador.
6. **Arte 100% procedural.** Modelos montados por código com primitivas arredondadas, gradientes por vértice, shader toon com faixa de luz e contorno invertido. Nenhum asset de terceiros e nenhuma imagem de referência no repositório. Árvores e rochas usam MultiMesh por pedaço de 16 × 16 tiles.
7. **Phaser removido na mesma PR.** `game.js`, `index.html`, `style.css`, `package.json` e `assets/` saem do repositório. O código continua no histórico (commit `abcb70a`) e o comportamento está descrito nas páginas de domínio.
8. **Regras em uma tabela.** Todo número de balanceamento fica em `scripts/rules.gd`. Os valores vindos do Phaser estão marcados no comentário e convertidos de pixel para tile (32 px = 1 tile).
9. **Build e CI.** `tools/build_web.sh` importa, roda o teste de fumaça e exporta. O workflow `.github/workflows/web.yml` faz isso em todo PR e push na `main`. Publicar no GitHub Pages só acontece se alguém rodar o workflow à mão marcando "deploy".

## Mudanças de regra em relação ao Phaser

O núcleo foi mantido (coleta, treino, torre, ondas, vitória e derrota). Estas mudanças foram de propósito:

| Mudança | Motivo |
| --- | --- |
| Mapa de 96 × 96 tiles em labirinto, sem rio nem ponte | Pedido de Pedro (ADR 0002) |
| Humanos contra homens-lagarto, com nomes novos (Operário, Cavaleiro, Guerreiro lagarto, Forte dos lagartos) | Pedido de Pedro |
| Novas unidades: Arqueiro (comprável, tecla **R**), Pescador e Xamã lagarto, Chefe lagarto | Usar as referências e dar par a cada papel |
| A partir da 3ª onda, um Xamã lagarto acompanha os guerreiros | Variar o combate com a unidade nova |
| Coleta em 3 golpes de 0,6 s por carga de 15 (o Phaser enchia em 6 quadros de animação) | Mesmo ritmo, legível no 3D |
| Operário procura outra árvore ou veio por perto quando o recurso acaba | Num mapa grande, parar de vez seria frustrante |
| Torre só pode ser erguida a até 14 tiles do posto | Substitui a regra "na sua margem do rio" |
| Minimapa de volta, HUD sempre visível | Dívidas 1 e 2 do protótipo Phaser |

## Consequências

- Rodar o jogo exige o Godot 4.8 (editor ou linha de comando) e os templates de export Web; ver [OPERATIONS.md](../OPERATIONS.md).
- O build Web pesa cerca de 32 MB (o motor em WebAssembly); o jogo em si tem cerca de 120 KB.
- Arte procedural é fácil de ajustar em código, mas tem teto de detalhe. Se Pedro quiser modelos feitos em ferramenta (Blender), eles entram em `assets/` e substituem `Art.unit_model` personagem por personagem.
- A IA lagarto ainda não gasta recursos; as ondas são por tempo.

## Alternativas consideradas

- **Visual 3D sobre cena 2D (sprites pré-renderizados).** Descartada: exigiria um pipeline de render offline e arte pronta, que não existe.
- **Godot com C#.** Descartada: sem export Web.
- **Export com threads.** Descartada nesta fase: exige COOP/COEP no servidor e complica a hospedagem.
- **Mapa desenhado à mão (TileMap/GridMap).** Adiado: o gerador permite iterar rápido no labirinto; um editor pode vir depois.
- **Manter o Phaser ao lado do Godot.** Descartada: duas bases de código com o mesmo jogo virariam duas fontes de verdade.
