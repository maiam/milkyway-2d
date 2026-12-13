# Domínio: economia e recursos

> Fonte de verdade: `START_RESOURCES`, `CARGO`, `TREE_STOCK`, `GOLD_STOCK`, `CHOP_TIME`, `DELIVER_COOLDOWN`, `COSTS` em `scripts/rules.gd`; `buy`, `_gather`, `_work` e `_deliver` em `scripts/match.gd`; `harvest_tree` e `nearest_tree` em `scripts/world_map.gd`.
> Última revisão: 2026-12-13, sobre a branch `godot-mapa-grande`.

## Recursos

| Recurso | Começa com | Onde se coleta | Estoque |
| --- | --- | --- | --- |
| Madeira | 100 | Árvores do labirinto | 120 por árvore; ao acabar, vira toco e libera a passagem |
| Ouro | 65 | Veios de ouro (11 no mapa) | 160 por veio; mostra "pouco" a partir de 80 e some o brilho ao esgotar |

Cada facção tem seu próprio estoque. O dos homens-lagarto sobe com os pescadores, mas ainda não é gasto.

## Custos

| Compra | Madeira | Ouro | Atalho |
| --- | --- | --- | --- |
| Operário | 0 | 40 | Q |
| Cavaleiro | 35 | 30 | W |
| Arqueiro | 30 | 25 | R |
| Torre de vigia | 75 | 0 | E |

Operário, cavaleiro e torre mantêm os custos do Phaser. O arqueiro é novo. A unidade comprada aparece ao lado do posto, virada para o centro do mapa, com o aviso "<nome> pronto para receber ordens.".

## Ciclo de coleta

1. Com operários selecionados, uma ordem sobre uma árvore ou um veio manda coletar.
2. O operário caminha até o recurso e dá 3 golpes de 0,6 s; cada golpe rende 5, até a carga de 15.
3. Cheio, ele leva a carga ao posto, entrega (0,45 s) e volta ao mesmo recurso.
4. Se a árvore cair ou o veio acabar, ele procura outra árvore a até 7 tiles ou outro veio a até 16 tiles. Sem nenhum, entrega o que tem e para, com o aviso "Não há mais árvores por perto." ou "O ouro por perto acabou.".
5. Na primeira entrega aparece o aviso "Operários coletam e entregam recursos automaticamente.".

Trocar o tipo de recurso descarta a carga do outro tipo. Uma ordem sobre o posto com carga manda entregar.

## Mudanças em relação ao Phaser

- A carga enche em 3 golpes de 0,6 s (no Phaser era a animação de corte); o ritmo é parecido.
- Procurar outra árvore ou veio por perto é novo, por causa do mapa grande.
- A madeira agora vem de um labirinto de cerca de 2 mil árvores, e cortar abre caminhos novos.
