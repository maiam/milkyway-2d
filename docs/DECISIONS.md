# Decisões

> Registro curto. Uma linha por decisão, com link para o ADR quando houver. Decisões que ainda não foram tomadas ficam em "Perguntas em aberto".
> Última revisão: 2026-12-13, sobre o commit `a87884e` (ADR 0004 proposta).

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
| 2026-12-13 | Trocar a apresentação 3D por 2D isométrico com arte pintada, em sete etapas | Pedro ("Planejar em 2D"), [ADR 0004](adr/0004-visual-2d-isometrico.md) | Proposta |

## Perguntas respondidas

### O "mundo novo" é um mapa ou um mundo maior? (2026-12-13)

Um mundo maior: mapa grande no estilo Warcraft e StarCraft, em Godot, na web. Ver [ADR 0002](adr/0002-migracao-para-godot-e-mundo-grande.md).

### Pontos técnicos da migração (2026-12-13)

3D de verdade, Godot 4.8 com GDScript, export sem threads, mapa de 96 × 96 gerado por semente, A* em grade, arte procedural, minimapa de volta. Ver [ADR 0003](adr/0003-implementacao-godot.md).

## Perguntas em aberto

- Onde publicar a build web (GitHub Pages está pronto, mas só manual; itch.io é outra opção).
- Herói ou líder humano equivalente ao Chefe lagarto (aguarda referência).
- IA lagarto com economia ou ondas só por tempo.
- Arte final do 2D isométrico: quem faz (Blender renderizado, artista, pintura à mão, IA com limpeza). Ver [ADR 0004](adr/0004-visual-2d-isometrico.md).
- Assets de terceiros: manter a regra atual ou liberar pacotes e fontes com licença registrada.
- Orientação da tela: manter horizontal ou passar a vertical.
- Renomear o projeto, já que "2D" não descreve mais o jogo.
