# Decisões

> Registro curto. Uma linha por decisão, com link para o ADR quando houver. Decisões que ainda não foram tomadas ficam em "Perguntas em aberto".
> Última revisão: 2026-12-13, sobre o commit `3aafa9d` (originais de arte fora do Git a partir do lote 3).

## Decisões registradas

| Data | Decisão | Origem | Status |
| --- | --- | --- | --- |
| 2026-12-11 | Protótipo em Phaser 3, JavaScript puro, uma cena em `game.js` | PR #1, [ADR 0001](adr/0001-arquitetura-atual.md) | Substituída (ADR 0002 e 0003) |
| 2026-12-11 | Arte em pixel art com folhas do Drive | PRs #1, #2, #5 | Substituída pela direção de arte da ADR 0002 |
| 2026-12-11 | O jogo abre sempre na horizontal | PRs #3, #6 | Vigente (`project.godot`, orientação paisagem) |
| 2026-12-11 | Câmera em CSS, mapa ampliado em 50% | PRs #4, #6 | Substituída pela câmera de RTS (ADR 0003) |
| 2026-12-11 | HUD só para leitores de tela | PR #4 | Substituída: HUD visível (ADR 0003) |
| 2026-12-13 | Documentação viva em `docs/` como memória operacional do projeto | PR #7 | Vigente |
| 2026-12-13 | Migrar para Godot na web, mapa grande em labirinto, arte cartoon 3D | Pedro, [ADR 0002](adr/0002-migracao-para-godot-e-mundo-grande.md) | Implementada |
| 2026-12-13 | Primeira fase: humanos contra homens-lagarto, personagens a partir das referências do Pedro | Pedro, [domains/faccoes-e-personagens.md](domains/faccoes-e-personagens.md) | Vigente |
| 2026-12-13 | Godot 4.8, GDScript, cena 3D no Compatibility, web sem threads, mapa gerado, A* em grade, arte procedural, Phaser removido | [ADR 0003](adr/0003-implementacao-godot.md) | Aceita (Pedro aprovou o merge do PR #8) |
| 2026-12-13 | Trocar a apresentação 3D por 2D isométrico com arte pintada, em sete etapas | Pedro ("Planejar em 2D"; arte por "IA com limpeza"), [ADR 0004](adr/0004-visual-2d-isometrico.md) | Parcialmente aceita: arte por IA com limpeza em uso desde o lote 1; troca da cena 3D ainda proposta |
| 2026-12-13 | Pôr o lote 1 no jogo antes da etapa 1: câmera isométrica 2:1 na cena 3D, cenário e posto em sprites, chão pintado | Pedro ("Colocar o Lote 1 no jogo"; merge do PR #14), [ADR 0005](adr/0005-lote-1-na-cena-3d.md) | Aceita (passo intermediário) |
| 2026-12-13 | O jogo é educativo, de uso pessoal e sem fins comerciais; a conferência de uso comercial dos termos da IA deixa de ser pendência | Pedro ("Não eh comercial. Eh jogo educativo pra uso pessoal") | Vigente |
| 2026-12-13 | Pedidos de IA a partir do lote 2: contorno `#2a1b2e` uniforme no estilo base, sem brilhos em estrela, fundo branco, base plana, peça de referência do lote 1 em cada pedido; N-11 vira a rocha baixa porque a N-09 saiu como monte | Revisão do lote 1 no chat; pedido do Pedro pela lista do lote 2; [assets/prompts/README.md](../assets/prompts/README.md#lições-do-lote-1) | Vigente (PR #17) |
| 2026-12-13 | Ferramenta de IA da arte: Gemini, nos lotes 1 e 2; sem conferência de termos comerciais enquanto o jogo for de uso pessoal | Pedro gerou as peças no Gemini; finalidade decidida por ele; [ADR 0004](adr/0004-visual-2d-isometrico.md#regra-de-licença-das-ferramentas-de-ia) | Vigente |
| 2026-12-13 | Originais de arte do lote 3 em diante no Google Drive do Pedro (`milkyway-2d/originais-arte`), registrados em `assets/ORIGEM.md`; lotes 1 e 2 ficam no repositório | Pedro ("Fora do Git (Drive)"), [ADR 0006](adr/0006-originais-de-arte-fora-do-git.md) | Vigente |

## Perguntas respondidas

### O "mundo novo" é um mapa ou um mundo maior? (2026-12-13)

Um mundo maior: mapa grande no estilo Warcraft e StarCraft, em Godot, na web. Ver [ADR 0002](adr/0002-migracao-para-godot-e-mundo-grande.md).

### Pontos técnicos da migração (2026-12-13)

3D de verdade, Godot 4.8 com GDScript, export sem threads, mapa de 96 × 96 gerado por semente, A* em grade, arte procedural, minimapa de volta. Ver [ADR 0003](adr/0003-implementacao-godot.md).

## Perguntas em aberto

- Onde publicar a build web (GitHub Pages está pronto, mas só manual; itch.io é outra opção).
- Herói ou líder humano equivalente ao Chefe lagarto (aguarda referência).
- IA lagarto com economia ou ondas só por tempo.
- Cena 2D (`Node2D`, etapa 1 da [ADR 0004](adr/0004-visual-2d-isometrico.md)) ou seguir com a cena 3D e sprites ([ADR 0005](adr/0005-lote-1-na-cena-3d.md)) antes da arte das unidades.
- Assets de terceiros e orientação da tela: os padrões da ADR 0004 (só fontes abertas; horizontal) valem até Pedro dizer outra coisa.
- Renomear o projeto, já que "2D" não descreve mais o jogo.
