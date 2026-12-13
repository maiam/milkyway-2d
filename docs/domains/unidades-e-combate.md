# Domínio: unidades e combate

> Fonte de verdade: `UNITS` e `MELEE_REACH` em `scripts/rules.gd`; `command`, `_think`, `_auto_target`, `_attack`, `_hit`, `_follow` e `_separate` em `scripts/match.gd`; seleção em `scripts/player_input.gd`.
> Última revisão: 2026-12-13, sobre a branch `godot-mapa-grande`.

## Tipos de unidade

Distâncias em tiles (1 tile = 32 px do Phaser). Quem e por que está em [faccoes-e-personagens.md](faccoes-e-personagens.md).

| Unidade | `kind` | Vida | Velocidade | Dano | Recarga | Alcance | Ataca sozinho a até | Origem |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Operário | `worker` | 48 | 2,16 | 5 | 0,65 s | corpo a corpo | não ataca sozinho | Peão do Phaser |
| Cavaleiro | `knight` | 90 | 2,44 | 20 | 0,65 s | corpo a corpo | 2,75 | Guarda do Phaser |
| Arqueiro | `archer` | 55 | 2,3 | 9 | 1,1 s | 4 | 4,5 | Novo |
| Pescador lagarto | `lizard_fisher` | 48 | 2,0 | 5 | 0,65 s | corpo a corpo | não ataca sozinho | Novo |
| Guerreiro lagarto | `lizard_warrior` | 63 | 1,59 | 9 | 0,65 s | corpo a corpo | 4,06 | Saqueador do Phaser |
| Xamã lagarto | `lizard_shaman` | 50 | 1,7 | 7 | 1,2 s | 3,6 | 4,5 | Novo |
| Chefe lagarto | `lizard_chief` | 220 | 1,6 | 16 | 1,0 s | corpo a corpo | 5 (não se afasta mais de 7 de casa) | Novo |

Corpo a corpo alcança o raio da unidade mais 0,31 tile. Raio: 0,375 (operário, arqueiro, pescador, xamã), 0,41 (cavaleiro, guerreiro), 0,47 (chefe).

## Seleção

- Clique seleciona uma unidade ou construção; Shift adiciona. Arrastar seleciona as unidades suas dentro do retângulo.
- **A** ou o botão "Exército (A)" seleciona todas as suas unidades.
- O anel de seleção usa a cor da facção.

## Ordens

| Alvo da ordem | Resultado |
| --- | --- |
| Unidade ou construção inimiga | Todos os selecionados atacam, inclusive operários |
| Veio de ouro | Operários coletam ouro; os demais vão até o ponto |
| Árvore | Operários coletam madeira; os demais vão até o ponto |
| Posto, com operário carregado | Operário entrega a carga |
| Chão | Todos andam até o ponto em formação |

## Combate

- Unidades com aggro atacam sozinhas o inimigo mais próximo dentro do alcance de aggro, quando estão paradas ou atacando uma construção. Unidades humanas andando sob ordem não desviam.
- Arqueiro, xamã e torre disparam projéteis visíveis (flecha, magia, raio); o dano é aplicado na hora.
- Os atacantes das ondas voltam para o posto quando o alvo morre.
- O Chefe volta para casa quando passa de 7 tiles de onde começou.

## Movimento

Busca de caminho, colisão e formação estão em [mapa-e-camera.md](mapa-e-camera.md).

## Mudanças em relação ao Phaser

- Velocidades e alcances convertidos de px para tiles; valores iguais aos do Phaser para operário, cavaleiro e guerreiro.
- Unidades novas: arqueiro, pescador, xamã e chefe.
- Colisão entre unidades e com o terreno (no Phaser só o rio bloqueava).
