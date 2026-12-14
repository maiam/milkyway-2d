# Decisões

> Registro curto. Uma linha por decisão, com link para o ADR quando houver. Decisões que ainda não foram tomadas ficam em "Perguntas em aberto".
> Última revisão: 2026-12-14, no PR da praça do posto no celular, sobre o commit `77c91b2`.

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
| 2026-12-13 | Trocar a apresentação 3D por 2D isométrico com arte pintada, em sete etapas | Pedro ("Planejar em 2D"; arte por "IA com limpeza"), [ADR 0004](adr/0004-visual-2d-isometrico.md) | Aceita: arte por IA com limpeza desde o lote 1; cena 2D pela ADR 0007 |
| 2026-12-13 | Pôr o lote 1 no jogo antes da etapa 1: câmera isométrica 2:1 na cena 3D, cenário e posto em sprites, chão pintado | Pedro ("Colocar o Lote 1 no jogo"; merge do PR #14), [ADR 0005](adr/0005-lote-1-na-cena-3d.md) | Substituída pela ADR 0007 |
| 2026-12-13 | O jogo é educativo, de uso pessoal e sem fins comerciais; a conferência de uso comercial dos termos da IA deixa de ser pendência | Pedro ("Não eh comercial. Eh jogo educativo pra uso pessoal") | Vigente |
| 2026-12-13 | Pedidos de IA a partir do lote 2: contorno `#2a1b2e` uniforme no estilo base, sem brilhos em estrela, fundo branco, base plana, peça de referência do lote 1 em cada pedido; N-11 vira a rocha baixa porque a N-09 saiu como monte | Revisão do lote 1 no chat; pedido do Pedro pela lista do lote 2; [assets/prompts/README.md](../assets/prompts/README.md#lições-do-lote-1) | Vigente (PR #17) |
| 2026-12-13 | Ferramenta de IA da arte: Gemini, nos lotes 1 e 2; sem conferência de termos comerciais enquanto o jogo for de uso pessoal | Pedro gerou as peças no Gemini; finalidade decidida por ele; [ADR 0004](adr/0004-visual-2d-isometrico.md#regra-de-licença-das-ferramentas-de-ia) | Vigente |
| 2026-12-13 | Originais de arte do lote 3 em diante no Google Drive do Pedro (`milkyway-2d/originais-arte`), registrados em `assets/ORIGEM.md`; lotes 1 e 2 ficam no repositório | Pedro ("Fora do Git (Drive)"), [ADR 0006](adr/0006-originais-de-arte-fora-do-git.md) | Vigente |
| 2026-12-14 | Personagens do lote 3 no jogo como folha inteira por vista (frente e costas, costas espelhada na limpeza), sem arma separada: o golpe é o corpo se inclinando e avançando. O Pescador lagarto é o operário dos lagartos; o Operário (P-01) entra junto | Pedido do Pedro ("Vamos colocar o lote 3 no jogo"); desvio do que [assets/prompts/personagens.md](../assets/prompts/personagens.md#dicas) previa (arma separada) por simplicidade, até haver animação | Vigente (PR do lote 3) |
| 2026-12-13 | Cena 2D isométrica antes da arte das unidades: mundo `Node2D` com Y-sort, `Sprite2D` por objeto, chão por shader, `Camera2D`, unidades, forte e torre provisórios desenhados em código; cena 3D removida | Pedro ("Cena 2D"), [ADR 0007](adr/0007-cena-2d-isometrica.md) | Aceita e implementada (PR #22, `850374c`, merge no sim do Pedro) |
| 2026-12-14 | Lote 3 = as seis folhas de personagem, na ordem Arqueiro, Cavaleiro, Guerreiro, Pescador, Xamã, Chefe; enquadramento com pés no chão e arma na mão direita; uma conversa do Gemini por peça com a P-01 (e o Guerreiro, para os lagartos) anexada; a vista de costas segue a P-01 e é espelhada quando entrar no jogo | Pedido do Pedro ("Quais são as próximas artes a fazer? Cria a lista e o prompt"); [assets/prompts/personagens.md](../assets/prompts/personagens.md) | Vigente (PR #23) |
| 2026-12-14 | Plano de progressão: mecânicas na ordem treino com tempo, população, operário que constrói, inimigo com economia, níveis de base, melhorias, névoa, herói com níveis, unidades de nível 2 e 3, som; lotes de arte 4 (ampliado) a 10 acompanhando as mecânicas; conteúdo novo com nomes originais, usando os clássicos só como convenção do gênero | Pedido do Pedro ("Faz uma analisa na web ... do warcraft E starcraft pra saber o que falta produzirmos") e escolha "Abrir o PR"; [plans/progressao-rts.md](plans/progressao-rts.md) | Vigente (PR #25); cada mecânica é um PR próprio |
| 2026-12-14 | Texturas de um mesmo shader 2D vão juntas num `Texture2DArray`; um shader `canvas_item` usa no máximo 7 texturas próprias, porque no celular o Godot Compatibility só deixa as unidades 1 a 7 livres | Correção da praça lilás no iPhone, relatada pelo Pedro; [CONVENTIONS.md](CONVENTIONS.md) | Vigente (PR da praça do posto) |

## Perguntas respondidas

### Cena 2D antes da arte das unidades, ou seguir na cena 3D com sprites? (2026-12-13)

Cena 2D ("Cena 2D", Pedro). Com isso o nome "milkyway-2d" volta a descrever o jogo, e renomear deixa de ser pendência. Ver [ADR 0007](adr/0007-cena-2d-isometrica.md).

### O "mundo novo" é um mapa ou um mundo maior? (2026-12-13)

Um mundo maior: mapa grande no estilo Warcraft e StarCraft, em Godot, na web. Ver [ADR 0002](adr/0002-migracao-para-godot-e-mundo-grande.md).

### Pontos técnicos da migração (2026-12-13)

3D de verdade, Godot 4.8 com GDScript, export sem threads, mapa de 96 × 96 gerado por semente, A* em grade, arte procedural, minimapa de volta. Ver [ADR 0003](adr/0003-implementacao-godot.md).

## Perguntas em aberto

- Onde publicar a build web (GitHub Pages está pronto, mas só manual; itch.io é outra opção).
- Herói ou líder humano equivalente ao Chefe lagarto (aguarda referência).
- IA lagarto com economia ou ondas só por tempo (o [plano de progressão](plans/progressao-rts.md) propõe economia como quarta mecânica).
- Animar as unidades por quadros antes de criar unidades novas, ou seguir com a folha inteira ([plano de progressão](plans/progressao-rts.md#em-aberto)).
- Assets de terceiros e orientação da tela: os padrões da ADR 0004 (só fontes abertas; horizontal) valem até Pedro dizer outra coisa.
