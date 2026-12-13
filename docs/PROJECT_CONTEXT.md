# Contexto do projeto

> Documento vivo. Atualize quando o propósito, o público ou o escopo do projeto mudarem.
> Última revisão: 2026-12-13, sobre o commit `abd1489`.

## O que é

**Milkyway 2D · Vale do Alvorecer** é um protótipo solo de estratégia em tempo real (RTS) em 2D, rodando no navegador com Phaser 3. O jogador controla o Posto do Alvorecer, na margem esquerda de um rio, coleta madeira e ouro, treina unidades, ergue torres e precisa destruir o Forte rival na margem direita antes que os saqueadores derrubem o seu posto.

O tema do projeto é "Vamos criar um mundo novo". Em 2026-12-13 Pedro decidiu o rumo ([ADR 0002](adr/0002-migracao-para-godot-e-mundo-grande.md)): migrar para Godot rodando na web, com um mapa grande no estilo dos RTS clássicos (Warcraft, StarCraft), um labirinto de árvores, rochas e ouro, e direção de arte cartoon 3D estilizada. A migração ainda não foi feita; o código descrito nesta pasta é o protótipo Phaser de hoje.

## Para quem

- Jogador casual, no navegador do computador ou do celular (o jogo abre sempre na horizontal e aceita toque).
- O autor (Pedro) como desenvolvedor e designer, trabalhando com apoio de agentes de IA.

## Escopo atual (protótipo Phaser)

Dentro do escopo hoje (ver [CURRENT_STATE.md](CURRENT_STATE.md)):

- Um único mapa fixo de 1152 × 640 px, com rio, ponte e estrada.
- Economia de dois recursos (madeira e ouro) coletados por peões.
- Três ações de compra: treinar peão, treinar guarda, erguer torre.
- Um inimigo sem economia, que envia ondas de saqueadores em intervalos fixos.
- Vitória ao destruir o Forte rival; derrota quando o Posto do Alvorecer cai.

Fora do escopo hoje: multijogador, salvamento de partida, som, campanha, IA inimiga com economia, mapas gerados, build publicada (itch.io ou outra).

## Escopo decidido para o mundo novo

- Godot, com export Web (continua jogável no navegador).
- Mapa grande, bem maior que a tela, no estilo Warcraft e StarCraft.
- Mundo "pintado" com árvores, rochas e ouro formando um labirinto.
- Arte cartoon 3D estilizada, com leitura clara em vista de cima para celular.

Os pontos técnicos ainda abertos estão na [ADR 0002](adr/0002-migracao-para-godot-e-mundo-grande.md#pontos-a-definir-na-implementação).

## Relação com outros projetos

- O repositório é independente. Não consome APIs, não tem backend e não faz parte do ecossistema MaiamApps (core e frontends).
- Os outros jogos do autor em Phaser (por exemplo River Raid, Keystone Kapers e Core Keeper) usam TypeScript e build para o itch.io. Este projeto segue outro caminho: a migração decidida é para Godot (ver [NEXT_STEPS.md](NEXT_STEPS.md)).

## Mapa da documentação

| Documento | Para que serve |
| --- | --- |
| [CURRENT_STATE.md](CURRENT_STATE.md) | O que existe e funciona hoje, dívidas técnicas e inconsistências conhecidas |
| [ARCHITECTURE.md](ARCHITECTURE.md) | Como o código está organizado e por onde passa cada fluxo |
| [CONVENTIONS.md](CONVENTIONS.md) | Padrões de código, idioma, assets, commits e PRs |
| [NEXT_STEPS.md](NEXT_STEPS.md) | Próximos passos em ordem recomendada |
| [DECISIONS.md](DECISIONS.md) | Registro curto de decisões e perguntas em aberto |
| [adr/](adr/) | Decisões de arquitetura detalhadas |
| [OPERATIONS.md](OPERATIONS.md) | Como rodar, verificar e regenerar assets |
| [CHANGELOG.md](CHANGELOG.md) | Histórico de mudanças por PR |
| [domains/](domains/) | Regras de cada domínio do jogo (economia, unidades, construções, mapa, interface, partida, arte) |
