# Domínio: economia e recursos

> Fonte de verdade: `cards`, `stats` e os métodos `reset`, `gather`, `canAfford`, `pay` e `buy` em `game.js`.
> Última revisão: 2026-12-13, sobre o commit `abd1489`.

## Recursos

| Recurso | Inicial | De onde vem |
| --- | --- | --- |
| Madeira (`wood`) | 100 | Árvores (`tree`): bétulas e pinheiros |
| Ouro (`gold`) | 65 | Veios de ouro (`gold`) |

Não há limite de população nem custo de manutenção. O contador de unidades (`pop`) é só informativo.

## Custos

| Ação | Madeira | Ouro | Atalho |
| --- | --- | --- | --- |
| Treinar peão | 0 | 40 | Q |
| Treinar guarda | 35 | 30 | W |
| Erguer torre | 75 | 0 | E |

Peão e guarda são pagos e aparecem na hora, ao lado do posto. A torre só é paga quando o jogador clica em um local válido (ver [construcoes.md](construcoes.md)). Nada é comprado com o jogo pausado, encerrado, sem recursos ou com o posto destruído.

## Fontes no mapa

| Fonte | Quantidade | Estoque cada | Total |
| --- | --- | --- | --- |
| Árvores | 33 (bétula e pinheiro alternados) | 120 | 3960 madeira |
| Veios de ouro | 6 (3 em cada margem) | 160 | 960 ouro |

Posições em `reset`. Os três veios da margem do jogador ficam perto da ponte (x entre 315 e 411); os outros três ficam na margem do inimigo.

## Ciclo de coleta

Só o peão coleta. Com um peão selecionado, uma ordem sobre árvore ou veio cria `order = {type: 'gather', target}`.

1. O peão anda até o recurso (até `raio do recurso + raio do peão`).
2. **Árvore:** toca a animação de corte por 0,6 s (6 quadros a 10 fps) e então pega a carga. **Ouro:** pega a carga assim que a recarga zera.
3. A carga é de até 15 unidades, tirada do estoque.
4. Com carga, o alvo passa a ser o Posto do Alvorecer. Ao chegar, a carga vai para o estoque do jogador e o peão espera 0,45 s.
5. O peão volta sozinho ao mesmo recurso enquanto ele tiver estoque. Se o recurso acabar, a ordem termina (com carga, ele entrega antes).

## Estados visuais dos recursos

- Árvore com estoque: `birch` ou `pine`. Ao zerar: `-fallen` por 0,8 s, depois `-stump` (toco).
- Veio: `gold-rich` acima de 80, `gold-low` de 1 a 80, `gold-empty` em 0.
- Recursos esgotados continuam no mapa como entidades, mas não podem ser alvo de ordens e não bloqueiam torres.

## Regras a preservar

- O custo exibido nos botões (`aria-label` e `title` em `index.html`) precisa bater com `cards`.
- Coletar sempre exige ir e voltar ao posto; não há depósitos intermediários.
