# Domínio: construções

> Fonte de verdade: `BUILDINGS` e `TOWER_BUILD_RADIUS` em `scripts/rules.gd`; `tower_fits`, `place_tower` e `_tower` em `scripts/match.gd`; posicionamento em `scripts/player_input.gd`; figuras do forte e da torre em `scripts/figure.gd`; sprite do posto em `scripts/sprites.gd`.
> Última revisão: 2026-12-13, sobre o commit `ac13281` (PR #8).

## Tipos

| Construção | `kind` | Dono | Vida | Tamanho (tiles) | Observação |
| --- | --- | --- | --- | --- | --- |
| Posto do Alvorecer | `keep` | Humanos | 350 | 3 × 3 | Recebe recursos; se cair, a partida é perdida |
| Forte dos lagartos | `fort` | Homens-lagarto | 310 | 3 × 3 | Origem das ondas; derrubá-lo vence a partida |
| Torre de vigia | `tower` | Humanos | 170 | 2 × 2 | Dano 23 a cada 0,95 s, alcance de cerca de 5 tiles, mira a unidade inimiga mais próxima |
| Veio de ouro | `gold` | Neutro | não tem | 2 × 2 | Recurso; bloqueia passagem enquanto existir |

Vida, dano, recarga e alcance da torre vêm do Phaser. Forte e torre feridos ganham rachaduras (figuras provisórias, [ADR 0007](../adr/0007-cena-2d-isometrica.md)). O Posto do Alvorecer é um sprite pintado (lote 1) e só se achata um pouco ao levar dano; ainda não tem estado de ferido nem bandeira.

## Posicionamento da torre

- **E**, ou a carta "Torre de vigia" no HUD, entra no modo de posicionamento, com o aviso "Escolha terreno livre perto do seu posto. Esc ou botão direito cancela.".
- Um fantasma verde ou vermelho segue o ponteiro. A torre cabe se as 4 células estiverem livres e o centro estiver a até 14 tiles do centro do posto.
- Clique ou toque válido constrói e paga 75 de madeira. Lugar inválido mostra "Aqui não dá: escolha terreno livre perto do seu posto.". Sem madeira, o aviso diz quanto falta.
- **Esc** ou botão direito cancela ("Posicionamento cancelado.").

## Mudanças em relação ao Phaser

- A regra "na sua margem do rio" virou "a até 14 tiles do posto", porque não há rio.
- O forte passou a se chamar Forte dos lagartos.
