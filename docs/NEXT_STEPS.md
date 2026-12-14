# Próximos passos

> Documento vivo. Reordene e risque itens conforme forem feitos ou decididos.
> Última revisão: 2026-12-14, no PR da praça do posto no celular, sobre o commit `77c91b2`.

## Em decisão

- **Plano de progressão de RTS.** Ordem proposta de mecânicas (treino com tempo, população, operário que constrói, inimigo com economia, níveis de base, melhorias, névoa, herói com níveis) e de lotes de arte 4 a 10, a partir de convenções do Warcraft e do StarCraft: [plans/progressao-rts.md](plans/progressao-rts.md). Vale quando Pedro aprovar o merge; cada mecânica é um PR próprio.
- **Arte que falta depois do lote 3.** Posto ferido e em ruínas, forte lagarto e torre de vigia (lote 4, [construcoes.md](../assets/prompts/construcoes.md)), bandeira do posto como sprite animado. Etapas 4 e 5 do [plano](plans/visual-2d-isometrico.md). O [plano de progressão](plans/progressao-rts.md) propõe ampliar o lote 4 com obra em andamento, Casa de colonos, Ninho de ovos, Caserna e Círculo de lanças.
- **Arma separada e animação.** Hoje o golpe é o corpo inteiro se inclinando. Separar a arma das folhas (ou pedir quadros de ataque e caminhada) quando o jogo precisar de animação melhor (dívida 14 em [CURRENT_STATE.md](CURRENT_STATE.md)).

## Ordem recomendada

1. **Jogar no celular e no computador.** Abrir o build web novo num celular real (primeiro conferir a praça do posto, corrigida neste PR) e jogar uma partida inteira com mouse. Anotar a taxa de quadros da cena 2D, o tamanho das unidades e o que incomoda nos controles (dívidas 1, 2 e 8 em [CURRENT_STATE.md](CURRENT_STATE.md)).
2. **Decidir onde publicar.** GitHub Pages já está pronto no workflow (só manual); itch.io é a outra opção. A decisão é do Pedro.
3. **Herói humano.** Um líder humano equivalente ao Chefe lagarto, quando Pedro mandar a referência ([domains/faccoes-e-personagens.md](domains/faccoes-e-personagens.md)).
4. **Balanceamento.** Ajustar arqueiro, xamã, chefe e o ritmo das ondas depois de partidas reais. Todos os números estão em `scripts/rules.gd`.
5. **IA lagarto com economia.** Usar a madeira que os pescadores juntam para treinar guerreiros e xamãs, em vez de ondas só por tempo.
6. **Mecânicas de progressão.** Treino com tempo e fila, população e operário que constrói, nessa ordem, como abre o [plano de progressão](plans/progressao-rts.md).
7. **Som.** Efeitos de corte, mineração, golpe, flecha, magia e música leve.
8. **Acessibilidade.** Avaliar o que o Godot permite expor a leitores de tela e manter informação importante visível e legível.

## Ainda válidos

- Testes: ampliar o teste de fumaça conforme regras novas entrarem.
- Editor ou seleção de mapa (outras sementes, mapas desenhados à mão).
- Menu inicial e tutorial curto.

## Descartados

- ~~Vite + TypeScript no projeto Phaser~~, ~~câmera do Phaser~~, ~~dividir `game.js`~~ (decisão de 2026-12-13, ADR 0002).
- ~~Tornar visível o HUD do `index.html` e remover PNGs órfãos~~: o código Phaser saiu na migração.

## Feito

- 2026-12-14: praça do posto lilás no iPhone corrigida: as nove texturas do chão viram um só `Texture2DArray`, dentro do limite de texturas do celular.
- 2026-12-14: as seis folhas do lote 3 enviadas ao Drive, em `milkyway-2d/originais-arte/lote-3/`.
- 2026-12-14: análise de convenções do Warcraft e do StarCraft e plano de progressão registrado em [plans/progressao-rts.md](plans/progressao-rts.md), só docs.
- 2026-12-14: lote 3 no jogo: as sete unidades usam as folhas pintadas (P-01 a P-07), com frente, costas e espelho; Chefe lagarto 1,3 vez maior; `tools/clean_art.py` limpa folhas de personagem e pula com aviso o original que não está na máquina.
- 2026-12-14: pedidos do lote 3 revistos (pés no chão, arma na mão direita, cesto do Pescador na cintura, fumaça do Xamã sem brilho, linha de referência por peça, ordem do lote).
- 2026-12-14: cena 2D isométrica no lugar da cena 3D ([ADR 0007](adr/0007-cena-2d-isometrica.md)): `Node2D`, `Camera2D`, ordenação por Y, chão por shader, figuras 2D provisórias para unidades, forte e torre. PR #22 na `main` (`850374c`), build web verde.
- 2026-12-13: decidido onde ficam os originais de arte: lotes 1 e 2 no repositório, do lote 3 em diante no Drive do Pedro, registrados em `assets/ORIGEM.md` ([ADR 0006](adr/0006-originais-de-arte-fora-do-git.md)).
- 2026-12-13: docs alinhados ao que está em uso: ADR 0004 parcialmente aceita, Gemini registrado como ferramenta dos lotes 1 e 2, andamento real das etapas no plano e capturas fora da importação do Godot.
- 2026-12-13: lote 2 limpo por script e no jogo: três estados do ouro, mais árvores e rochas, enfeites espalhados e seis chãos novos (PR #19, `4b31515`).
- 2026-12-13: lote 2 gerado pelo Pedro no Gemini e aprovado peça por peça; 15 originais em `assets/originais/lote-2/` e registro em `assets/ORIGEM.md`.
- 2026-12-13: pedidos de IA ajustados com as lições do lote 1 antes do lote 2 (contorno `#2a1b2e` uniforme no estilo base, base plana, sem brilhos em estrela, fundo branco, referência por peça, N-11 virou a rocha baixa).
- 2026-12-13: lote 1 limpo por script (`tools/clean_art.py`) e no jogo com câmera isométrica 2:1 ([ADR 0005](adr/0005-lote-1-na-cena-3d.md)); PR #14 na `main` (`dde7dd1`), build web verde.

- 2026-12-13: documentação viva e registro da decisão de migrar para Godot (PR #7).
- 2026-12-13: lote 1 de arte gerado com IA e aprovado por Pedro; originais e registro de origem no repositório.
- 2026-12-13: migração para Godot (PR #8) com export web, mapa grande em labirinto, arte cartoon 3D procedural, humanos contra homens-lagarto, HUD visível e minimapa ([ADR 0003](adr/0003-implementacao-godot.md)).
