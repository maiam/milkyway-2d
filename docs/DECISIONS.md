# Decisões

> Registro curto. Uma linha por decisão, com link para o ADR quando houver. Decisões que ainda não foram tomadas ficam em "Perguntas em aberto".
> Última revisão: 2026-12-13.

## Decisões registradas

| Data | Decisão | Origem | Status |
| --- | --- | --- | --- |
| 2026-12-11 | Protótipo em Phaser 3, JavaScript puro, uma cena em `game.js`, sem build, servido como arquivos estáticos | PR #1, registrada em [ADR 0001](adr/0001-arquitetura-atual.md) | Estado de hoje; será substituída pela ADR 0002 |
| 2026-12-11 | Arte em pixel art com `nearest-neighbor`; sprites animados vêm de folhas do Drive em quadros de 64 × 64 px | PRs #1, #2, #5 | Estado de hoje; substituída pela nova direção de arte (ADR 0002) |
| 2026-12-11 | O jogo abre sempre na horizontal; em retrato a página é girada por CSS | PRs #3, #6 | Vigente (a horizontal se mantém na migração) |
| 2026-12-11 | Mapa ocupa a tela toda, com botões sobrepostos e câmera feita em CSS | PRs #4, #6 | Estado de hoje; deixa de existir com a migração |
| 2026-12-11 | Mapa ampliado em 50% (`mapZoom = 1.5`) | PR #6 | Estado de hoje |
| 2026-12-11 | Recursos, seleção, dicas e fim de partida só no bloco para leitores de tela | PR #4 (não descrito no PR) | Tratada como dívida; ver [CURRENT_STATE.md](CURRENT_STATE.md) |
| 2026-12-13 | Documentação viva em `docs/` como memória operacional do projeto | PR de documentação | Vigente |
| 2026-12-13 | **Migrar para Godot rodando na web, com mapa grande no estilo RTS clássico, labirinto de árvores, rochas e ouro, e direção de arte cartoon 3D estilizada** | Pedro, registrada em [ADR 0002](adr/0002-migracao-para-godot-e-mundo-grande.md) | Aceita; implementação pendente |

## Perguntas respondidas

### O "mundo novo" é um mapa ou um mundo maior? (respondida em 2026-12-13)

Um mundo maior: mapa grande no estilo Warcraft e StarCraft, em Godot, na web. Ver [ADR 0002](adr/0002-migracao-para-godot-e-mundo-grande.md).

## Perguntas em aberto

Definir durante a migração (detalhes na [ADR 0002](adr/0002-migracao-para-godot-e-mundo-grande.md#pontos-a-definir-na-implementação)):

- Cena 3D de verdade ou visual 3D sobre uma cena 2D.
- Versão do Godot e linguagem (GDScript ou C#).
- Tamanho do mapa, como ele é editado e como funciona a busca de caminho no labirinto.
- Onde publicar a build web.
- Origem da arte nova.
- Se o minimapa volta (removido no PR #4; faz sentido num mapa grande).
- O núcleo de regras descrito em [domains/](domains/) é mantido como está ou ajustado para o mapa grande (por exemplo, inimigo com economia).
