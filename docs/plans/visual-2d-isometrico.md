# Plano: visual 2D isométrico

> Documento vivo. Plano da [ADR 0004](../adr/0004-visual-2d-isometrico.md) (aceita: arte com IA em uso desde o lote 1; cena 2D pela [ADR 0007](../adr/0007-cena-2d-isometrica.md)).
> Última revisão: 2026-12-14, no PR do lote 3 no jogo, sobre o commit `1228250`.

O jogo troca a cena 3D procedural por um mundo 2D isométrico com arte pintada, sem mexer nas regras. As capturas do Top Heroes que Pedro mandou são só referência de estilo: não entram no repositório e nada é traçado, recortado ou gerado a partir delas.

## Guia de estilo

| Item | Regra |
| --- | --- |
| Câmera | Isométrica 2:1, sem rotação. Zoom padrão mostra uns 18 tiles de largura em 1280 × 720 |
| Tile do chão | Losango de 128 × 64 px na resolução base; arte pintada a 256 × 128 e reduzida |
| Personagem | Chibi: cabeça com cerca de 40% da altura, corpo curto, mãos e pés grandes. Quadro de 128 × 128 px, altura de 70 a 90 px. Chefe lagarto 1,3 vez maior |
| Construções | Posto e forte 3 × 3 tiles; torre e veio de ouro 2 × 2 |
| Contorno | `#2a1b2e` (igual a `Art.OUTLINE`), 3 a 4 px nas unidades, 4 a 6 px nas construções, linhas internas mais finas |
| Luz | Do alto à esquerda; uma faixa de luz e uma de sombra por peça; sombra puxada para roxo frio |
| Sombra no chão | Elipse escura translúcida sob unidades, árvores e construções |
| Paleta | Base em `Art.P`: grama verde-limão, caminhos areia, troncos quentes, rochas cinza-azuladas, ouro amarelo. Saturação alta no que se mexe, mais baixa no chão |
| Chão | Grama pintada com manchas, caminhos de borda suave, sem grade visível |
| Natureza | Bosques fechados, 2 a 3 árvores por tile de floresta, com variação de tamanho; rochas em montes; ouro como pedras com veios brilhando |
| Leitura | Silhueta (chapéu, capacete, máscara) e anel da facção identificam cada unidade de longe |

- **Humanos:** azul `#2c64dc` com amarelo e prata. Operário (capacete amarelo, colete laranja, marreta), Cavaleiro (armadura prata, capa vermelha, escudo azul), Arqueiro (gorro verde com pena, cachecol amarelo, arco). Telhados azuis, pedra clara e madeira.
- **Homens-lagarto:** pele `#2b9a62`, barriga creme, vermelho `#c92a36` e osso. Pescador (chapéu de palha, cesto), Guerreiro (lança e escudo de pedra), Xamã (máscara vermelha, cabaça), Chefe (cocar, capa, cetro dourado). Paliçada, palha e ossos.

## Peças de arte

Personagens pintados em partes e animados no Godot, em duas vistas (frente e costas em 3/4) com espelho horizontal.

| Grupo | Peças | Quantidade |
| --- | --- | --- |
| Humanos | Operário, Cavaleiro, Arqueiro (parado, andando, golpe ou coleta, dano, morte) | 3 × 2 vistas |
| Homens-lagarto | Pescador, Guerreiro, Xamã, Chefe | 4 × 2 vistas |
| Herói humano | Par do Chefe lagarto, quando houver referência | 1 |
| Construções | Posto, Forte, Torre: inteira, ferida, em ruínas; fantasma da torre | 3 × 3 + 1 |
| Chão | Grama (4), grama escura, caminho, praça humana, praça lagarta, chão de floresta, transições | cerca de 12 + bordas |
| Natureza | Pinheiro (3), copa redonda (3), toco, rocha (3), monte de rochas, ouro (cheio, pouco, vazio) | 15 |
| Enfeites | Flores, tufos, cogumelos, pedrinhas | 8 a 10 |
| Efeitos | Flecha, magia, disparo da torre, poeira, faísca, marcador, anel, sombra | 10 |
| Retorno de jogo | Números de dano, ícones saltando, +15 ao entregar | 3 |
| Interface | Ícones de recurso, molduras, cartas, botões, barra de recursos, fonte | 12 a 15 |

Prédios e unidades além destes (população, quartéis, melhorias, níveis de base, nível 2 e 3) estão propostos no [plano de progressão](progressao-rts.md#lotes-de-arte-em-ordem), lote a lote.

## Como produzir

Escolha do Pedro (2026-12-13): **arte gerada com IA e limpa à mão**. O passo a passo de consistência e a regra de licença estão na [ADR 0004](../adr/0004-visual-2d-isometrico.md#arte-gerada-com-ia).

- **Provisória (etapa 1):** `tools/render_sprites.gd` fotografa os modelos procedurais atuais na câmera isométrica e grava folhas de sprites.
- **Final:** cada personagem começa por uma folha com frente e costas em 3/4, gerada a partir do render provisório e aprovada antes do resto. Depois vêm as partes recortadas, o contorno refeito, as cores reduzidas à paleta por `tools/palette_lock` e a animação no Godot.
- **Pedidos:** um modelo por grupo em [`assets/prompts/`](../../assets/prompts/README.md), com a lista de peças por lote e um pedido pronto para cada uma; nunca citar outro jogo, estúdio, personagem ou artista; nunca usar imagem de terceiros como entrada.
- **Registro:** cada peça em [`assets/ORIGEM.md`](../../assets/ORIGEM.md) (ferramenta, modelo, data, plano, pedido, entradas, limpeza feita) e resumida em [domains/arte-e-assets.md](../domains/arte-e-assets.md).
- **Ferramenta:** o Gemini, escolhido pelo Pedro, nos lotes 1 e 2. Como o jogo é educativo e de uso pessoal, os termos de uso comercial não precisam ser conferidos; se isso mudar, conferir antes. Trocar de ferramenta ou assinar um plano pago é decisão do Pedro.

## Etapas

Cada etapa é um PR, com merge só no sim do Pedro.

1. **Base 2D com arte provisória.** `TileMapLayer` isométrico, Y-sort, `Camera2D`, clique tela → tile, sprites provisórios. A cena 3D sai no mesmo PR. Pronto quando a partida joga como hoje, `SMOKE OK` e CI verde.
2. **Fatia de estilo (portão).** Uma área com arte final: chão, bosque, ouro, Posto e Operário animado. Pronto quando Pedro aprovar.
3. **Terreno e natureza.** Terrenos com transição, caminhos entre salas, bosques densos, montes de rocha, enfeites. Forma do mapa e A* não mudam.
4. **Personagens.** Os seis restantes, em partes, todas as animações; herói humano quando houver referência.
5. **Construções.** Estados inteira, ferida, em ruínas; fantasma da torre.
6. **Acabamento.** Números de dano, ícones saltando até a barra, piscada de dano, poeira, faíscas, tremida leve.
7. **Interface e aparelho real.** Pele nova do HUD e rodada de desempenho em celular real e computador com mouse.

### Andamento (2026-12-14)

A ordem real saiu diferente da planejada:

- **Etapa 1:** feita depois dos lotes 1 e 2 ([ADR 0007](../adr/0007-cena-2d-isometrica.md), Pedro escolheu "Cena 2D"). Antes disso, pela [ADR 0005](../adr/0005-lote-1-na-cena-3d.md), a arte entrou na cena 3D com câmera isométrica. Desvios: `Sprite2D` com Y-sort em vez de `TileMapLayer`; arte provisória desenhada em código (`scripts/figure.gd`) em vez de renders do 3D; `EntityView` separado ficou para depois. A medição de quadros por segundo com 60 unidades no Chromium do CI não foi feita (sem export local); fica para a etapa 7, no celular.
- **Etapa 2:** em parte. Chão, bosque, ouro e Posto estão no jogo (lote 1, PR #14); o Operário entrou junto com o lote 3, sem partes separadas nem animação por quadros.
- **Etapa 3:** adiantada. O lote 2 (mais árvores e rochas, ouro nos três estados, enfeites e chãos) entrou no jogo no PR #19 (`4b31515`). Transições continuam por shader.
- **Etapa 4:** em parte. As seis folhas (lote 3, [personagens.md](../../assets/prompts/personagens.md)) foram geradas e aprovadas pelo Pedro e estão no jogo como folha inteira por vista. Desvio: sem partes recortadas, sem arma separada e sem animação por quadros; o golpe é o corpo se inclinando. Falta o herói humano.
- **Etapas 5 a 7:** não começadas.

## O que muda no código

Projeção única: um ponto `(x, y)` em tiles vai para a tela em `((x − y) × 64, (x + y) × 32)`; o clique volta pela conta inversa.

| Script | Depois |
| --- | --- |
| `scripts/iso.gd` (novo) | Projeção tile ↔ tela e tamanho do tile; única fonte dessa conta |
| `entity.gd` | Estado puro, sem desenho |
| `entity_view.gd` (novo) | `Node2D` com sprite animado, sombra, anel e barra de vida |
| `match.gd` | `Node`; sinal `shot` com `Vector2` em tiles mais altura |
| `world_map.gd` | `TileMapLayer` de chão e de objetos (Y-sort); árvore cortada vira tile de toco |
| `rts_camera.gd` | `Camera2D` com pan, zoom no ponteiro e na pinça, limites do losango |
| `player_input.gd` | Clique → mundo → tile pela projeção inversa |
| `effects.gd`, `overlay.gd` | Nós 2D, `CPUParticles2D`, rótulos de dano reaproveitados |
| `art.gd`, `shaders/` | Fora do jogo; base da arte provisória até saírem |
| `minimap.gd`, `hud.gd` | Minimapa em losango; HUD com pele nova na etapa 7 |
| `main.gd`, `scenes/main.tscn` | Raiz `Node2D` com nó pai de Y-sort para objetos e unidades |
| `tests/smoke_test.gd` | Mantém as 21 checagens e ganha a ida e volta da projeção |
| `assets/` (novo) | Atlas e tilesets, com origem e licença de cada peça |

Sprites têm origem no ponto onde tocam o chão; construções usam o canto mais à frente da área que ocupam. A direção da animação vem do vetor de movimento: para baixo a vista de frente, para cima a de costas, espelho para esquerda e direita.

## Desempenho

- Arte abaixo de 10 MB, além dos cerca de 32 MB do motor.
- Um atlas por grupo (facção, natureza, chão, interface), até 2048 × 2048.
- Mapa em `TileMapLayer`, que desenha por blocos e só o que está na tela.
- Compressão de textura ligada no preset Web; mipmaps só onde o zoom afasta muito.
- Etapa 1 mede quadros por segundo com 60 unidades na tela no Chromium do CI; etapa 7 confirma em celular real.

## Decisões do Pedro

| Decisão | Situação |
| --- | --- |
| Quem faz a arte final | IA com limpeza (escolha do Pedro, 2026-12-13) |
| Assets de terceiros | Padrão: só fontes com licença aberta; o resto feito para o projeto |
| Orientação da tela | Padrão: horizontal |
| Ferramenta de IA e plano | Gemini nos lotes 1 e 2; jogo de uso pessoal, sem conferência de termos comerciais (2026-12-13) |
| Cena 2D (etapa 1) ou cena 3D com sprites | Cena 2D (escolha do Pedro, 2026-12-13; [ADR 0007](../adr/0007-cena-2d-isometrica.md)) |
