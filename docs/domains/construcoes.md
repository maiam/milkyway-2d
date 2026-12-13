# Domínio: construções

> Fonte de verdade: `stats`, `cards` e os métodos `reset`, `buy`, `towerFits`, `placeTower`, `cancelTower` e `fight` em `game.js`.
> Última revisão: 2026-12-13, sobre o commit `abd1489`.

## Tipos

| Construção | `kind` | Lado | Vida | Raio | Posição inicial | Ataca |
| --- | --- | --- | --- | --- | --- | --- |
| Posto do Alvorecer | `keep` | jogador | 350 | 36 | (192, 281) | não |
| Forte rival | `enemy` | inimigo | 310 | 38 | (956, 278) | não |
| Torre de vigia | `tower` | jogador | 170 | 25 | erguida pelo jogador | sim |

Posto e forte trocam para o sprite `-damaged` quando chegam a metade da vida ou menos.

## Papel do posto

- Ponto de entrega de recursos dos peões.
- Local onde peões e guardas treinados aparecem.
- Se cair, a partida termina em derrota e nenhuma compra é aceita.

## Papel do forte

- Origem das ondas de saqueadores (ver [partida-e-inimigo.md](partida-e-inimigo.md)).
- Destruí-lo é a condição de vitória.

## Torre de vigia

- Custo: 75 madeira, pago só ao confirmar o local.
- **E** ou o botão de torre entram no modo de posicionamento; um círculo segue o cursor, amarelo se o local serve, vermelho se não.
- Local válido: na margem do jogador (x entre 38 e 497), com y entre 115 e 607, e a mais de `raio da entidade + 31` px de qualquer entidade viva que não seja recurso esgotado (unidades, construções, árvores e veios com estoque bloqueiam).
- Cancelar: **Esc**, botão direito, ou **E** ou o botão de torre de novo. No toque, só pelo botão de torre.
- Ataque automático ao inimigo mais próximo a até 159 px (descontado o raio do alvo), 23 de dano a cada 0,95 s, com um traço do topo da torre até o alvo.

## Regras a preservar

- Torres só na margem do jogador. Expandir isso é uma decisão de design, não um ajuste.
- Não há reparo, venda nem fila de produção.
