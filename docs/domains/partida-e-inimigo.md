# Domínio: partida e inimigo

> Fonte de verdade: `FIRST_RAID`, `RAID_INTERVAL`, `RAID_SIZE`, `SHAMAN_FROM_RAID` e `START_UNITS` em `scripts/rules.gd`; `start`, `_raids`, `_auto_target`, `_kill` e `_finish` em `scripts/match.gd`; pausa e fim em `scripts/hud.gd`.
> Última revisão: 2026-12-13, sobre a branch `godot-mapa-grande`.

## Início

- Humanos: Posto do Alvorecer, 3 operários e 1 cavaleiro, 100 de madeira e 65 de ouro.
- Homens-lagarto: Forte dos lagartos, 3 guerreiros, 2 pescadores (já coletando madeira) e o Chefe lagarto.
- Aviso inicial: "Selecione um operário e dê uma ordem sobre uma árvore ou um veio de ouro.".
- O HUD mostra o objetivo: "Objetivo: derrube o Forte dos lagartos, a nordeste.".

## Ondas

- A primeira sai aos 38 s; depois, a cada 31 s. O HUD mostra a contagem ("Próximo ataque lagarto em Ns").
- Cada onda tem 2 guerreiros lagarto; da 3ª em diante, mais 1 xamã lagarto.
- A onda sai do forte rumo ao posto, com o aviso "Os homens-lagarto saíram do forte rumo ao seu posto!".
- No caminho, os atacantes desviam para unidades humanas que chegam perto e depois voltam para o posto.

## Defesa do forte

- Os guerreiros iniciais e o Chefe ficam no forte e atacam humanos que se aproximam.
- O Chefe não persegue além de 7 tiles do lugar onde começou e volta para lá quando fica sem alvo.

## Fim

- Vitória quando o Forte dos lagartos cai: "O vale é seu!".
- Derrota quando o Posto do Alvorecer cai: "O posto caiu".
- A tela final tem o botão "Jogar de novo", que recomeça com o mesmo mapa.

## Pausa

- **Espaço** ou o botão "Pausar" para a simulação e mostra "Partida pausada". "Continuar" ou Espaço volta.
- "Recomeçar" reinicia a partida a qualquer momento.

## Mudanças em relação ao Phaser

- Os tempos das ondas e o tamanho base (2) são os do Phaser. O xamã a partir da 3ª onda, os pescadores e o Chefe são novos.
- O inimigo ainda não tem economia que use o que coleta (ver [NEXT_STEPS.md](../NEXT_STEPS.md)).
