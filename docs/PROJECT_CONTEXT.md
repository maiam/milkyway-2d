# Contexto do projeto

> Documento vivo. Atualize quando o propósito, o público ou o escopo do projeto mudarem.
> Última revisão: 2026-12-13, sobre o commit `2029ad6` (finalidade: uso pessoal).

## O que é

**Milkyway 2D · Vale do Alvorecer** é um protótipo solo de estratégia em tempo real (RTS) feito em Godot 4.8 e jogável no navegador. O jogador comanda os humanos do Posto do Alvorecer, coleta madeira e ouro, treina operários, cavaleiros e arqueiros, ergue torres e precisa derrubar o Forte dos homens-lagarto antes que as ondas deles derrubem o posto.

O tema do projeto é "Vamos criar um mundo novo". Em 2026-12-13 Pedro decidiu o rumo: Godot rodando na web, mapa grande no estilo dos RTS clássicos, labirinto de árvores, rochas e ouro, arte cartoon 3D estilizada ([ADR 0002](adr/0002-migracao-para-godot-e-mundo-grande.md)), e humanos contra homens-lagarto nesta primeira fase ([domains/faccoes-e-personagens.md](domains/faccoes-e-personagens.md)). Como isso foi implementado está na [ADR 0003](adr/0003-implementacao-godot.md).

O nome "2D" vem do protótipo original em Phaser; o jogo hoje é uma cena 3D vista em isométrico, com cenário pintado; a troca para uma cena 2D isométrica, prevista na [ADR 0004](adr/0004-visual-2d-isometrico.md), ainda está em decisão. Renomear o repositório é decisão do Pedro.

## Para quem

- Jogador casual, no navegador do computador ou do celular (o jogo abre na horizontal e aceita toque).
- O autor (Pedro) como desenvolvedor e designer, trabalhando com apoio de agentes de IA.

Finalidade: jogo educativo, de uso pessoal e sem fins comerciais (Pedro, 2026-12-13: "Não eh comercial. Eh jogo educativo pra uso pessoal").

## Escopo atual

Dentro do escopo (ver [CURRENT_STATE.md](CURRENT_STATE.md)):

- Um mapa de 96 × 96 tiles gerado a partir de uma semente fixa, em labirinto.
- Duas facções: humanos (jogador) e homens-lagarto (IA), com sete personagens.
- Economia de madeira e ouro; compra de operário, cavaleiro, arqueiro e torre.
- Inimigo que manda ondas por tempo; chefe que guarda o forte.
- Vitória ao derrubar o forte; derrota quando o posto cai.

Fora do escopo hoje: multijogador, salvamento, som, campanha, IA inimiga que gasta recursos, outros mapas, build publicada.

## Relação com outros projetos

- O repositório é independente. Não consome APIs, não tem backend e não faz parte do ecossistema MaiamApps (core e frontends).
- Os outros jogos do autor em Phaser usam TypeScript e build para o itch.io. Este segue em Godot.

## Mapa da documentação

| Documento | Para que serve |
| --- | --- |
| [CURRENT_STATE.md](CURRENT_STATE.md) | O que existe e funciona hoje, dívidas técnicas e inconsistências conhecidas |
| [ARCHITECTURE.md](ARCHITECTURE.md) | Como o código está organizado e por onde passa cada fluxo |
| [CONVENTIONS.md](CONVENTIONS.md) | Padrões de código, idioma, arte, commits e PRs |
| [NEXT_STEPS.md](NEXT_STEPS.md) | Próximos passos em ordem recomendada |
| [DECISIONS.md](DECISIONS.md) | Registro curto de decisões e perguntas em aberto |
| [adr/](adr/) | Decisões de arquitetura detalhadas |
| [OPERATIONS.md](OPERATIONS.md) | Como rodar, testar, gerar o build web e publicar |
| [CHANGELOG.md](CHANGELOG.md) | Histórico de mudanças por PR |
| [domains/](domains/) | Regras de cada domínio do jogo (facções, economia, unidades, construções, mapa, interface, partida, arte) |
