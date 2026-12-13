# Domínio: partida e inimigo

> Fonte de verdade: os métodos `reset`, `update`, `togglePause` e `announceMatchState` em `game.js`.
> Última revisão: 2026-12-13, sobre o commit `abd1489`.

## Objetivo

Destruir o Forte rival, além da ponte, sem perder o Posto do Alvorecer.

## Início (`reset`)

| Lado | Entidades |
| --- | --- |
| Jogador | Posto do Alvorecer; 3 peões e 1 guarda ao lado do posto |
| Inimigo | Forte rival; 3 saqueadores parados perto do forte |
| Neutro | 33 árvores e 6 veios de ouro |

Recursos iniciais: 100 madeira e 65 ouro. O posto começa selecionado e a visão começa nele.

## Comportamento do inimigo

O inimigo não tem economia nem produção além das ondas.

- Os 3 saqueadores iniciais defendem a área do forte: ficam parados e atacam qualquer unidade ou construção do jogador a até 130 px.
- **Ondas:** a primeira sai aos 38 s de jogo; depois, uma a cada 31 s. Cada onda tem 2 saqueadores que nascem ao lado do forte e marcham até o Posto do Alvorecer, atacando o que encontrarem a até 130 px.
- A dificuldade não aumenta com o tempo: as ondas têm sempre o mesmo tamanho e intervalo.
- O forte não ataca.

## Tempo

- `elapsed` conta o tempo de jogo; não avança pausado ou encerrado.
- Cada quadro avança no máximo 0,05 s, então quedas de quadros deixam o jogo mais lento em vez de dar saltos.

## Pausa e reinício

- Espaço ou o botão Pausar alternam a pausa. Pausado, nada se move e não se aceitam ordens nem compras.
- O botão Recomeçar aparece pausado ou no fim e chama `reset`, que recria toda a partida.

## Fim de partida

| Condição | Resultado | Mensagem |
| --- | --- | --- |
| Vida do forte chega a 0 | Vitória | O vale é seu! |
| Vida do posto chega a 0 | Derrota | O posto caiu |

No fim, a simulação para, os comandos ficam desabilitados, o botão Pausar some e o Recomeçar aparece. A mensagem só vai para o leitor de tela (dívida 1 em [CURRENT_STATE.md](../CURRENT_STATE.md)).
