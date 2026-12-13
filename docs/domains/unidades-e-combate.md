# Domínio: unidades e combate

> Fonte de verdade: `stats`, `animatedUnits` e os métodos `command`, `move`, `fight`, `nearestEnemy` e `update` em `game.js`.
> Última revisão: 2026-12-13, sobre o commit `abd1489`.

## Tipos de unidade

| Unidade | `kind` | Lado | Vida | Raio | Velocidade (px/s) | Dano | Recarga | Ataca sozinho a até |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Peão | `worker` | jogador | 48 | 12 | 69 | 5 | 0,65 s | não ataca sozinho |
| Guarda | `guard` | jogador | 90 | 13 | 78 | 20 | 0,65 s | 88 px |
| Saqueador | `raider` | inimigo | 63 | 13 | 51 | 9 | 0,65 s | 130 px |

Torre, posto e forte estão em [construcoes.md](construcoes.md). Velocidade, dano, recarga e alcance de aggro são literais no código, não estão em tabela (dívida 10 em [CURRENT_STATE.md](../CURRENT_STATE.md)).

## Seleção

- Clique em uma unidade ou construção do jogador seleciona só ela; com Shift, adiciona.
- Arrastar um retângulo seleciona as unidades do jogador dentro dele (construções ficam de fora).
- **A** seleciona todas as unidades do jogador.
- Clique em terreno vazio, sem Shift, limpa a seleção.
- O alvo de um clique é a entidade viva mais à frente (maior `y`) cuja caixa de clique contém o ponto (`hit` e `canHit`).

## Ordens

Botão direito (ou toque fora de uma unidade própria, com algo selecionado) sobre:

| Alvo | Resultado |
| --- | --- |
| Entidade inimiga | `attack` para todas as unidades selecionadas, inclusive peões |
| Árvore ou veio | `gather` para os peões; as demais unidades só se movem até lá |
| Terreno | `move` em formação de até 4 colunas (23 px entre colunas, 22 px entre linhas) |

Um marcador animado mostra o ponto da ordem (vermelho se for ataque).

## Movimento

- Linha reta até o destino, sem colisão entre unidades nem busca de caminho.
- O rio só pode ser cruzado pela ponte: quem atravessa vai primeiro até a margem na altura da ponte (`BRIDGE`, y = 337) e então segue em frente.
- `validPoint` limita destinos ao mapa (x de 15 a 1137, y de 83 a 626) e empurra para a margem pontos dentro do rio fora da ponte.

## Combate

- Corpo a corpo: a unidade ataca quando está a até `raio do alvo + raio próprio + 10` do alvo; senão, anda até ele.
- Cada golpe tira o dano fixo da tabela e faz o alvo piscar por 0,18 s.
- Sem ordem, guardas e saqueadores atacam o inimigo mais próximo dentro do alcance de aggro. Peões ficam parados.
- Saqueadores de onda (`rush`) marcham até o Posto do Alvorecer quando não há inimigo por perto.
- Unidades com vida zero somem no mesmo quadro. Barras de vida aparecem quando a entidade está ferida ou selecionada.

## Treino

Peão e guarda aparecem perto do posto, em uma grade de 4 × 3 posições a partir de (posto + 53, posto + 33), e já ficam selecionados. Custos em [economia.md](economia.md).

## Animação

| Unidade | Estados | Quadros e fps |
| --- | --- | --- |
| Peão | `idle`, `walk`, `chop`, `carry`, `carry-gold` | idle 4 a 4 fps; demais 6 a 10 fps |
| Guarda | `idle`, `walk`, `attack` | idle 4 a 4 fps; demais 6 a 10 fps; golpe dura 0,6 s |
| Saqueador | quadros estáticos `raider-0..2` | 0 parado; 1 e 2 alternam ao andar |

Detalhes dos arquivos em [arte-e-assets.md](arte-e-assets.md).
