# Próximos passos

> Documento vivo. Reordene e risque itens conforme forem feitos ou decididos.
> Última revisão: 2026-12-13, sobre o commit `5291d7c` (originais do lote 2 no repositório).

## Em decisão

- **Visual 2D isométrico (proposto).** Se Pedro aceitar a [ADR 0004](adr/0004-visual-2d-isometrico.md), seguir as sete etapas de [plans/visual-2d-isometrico.md](plans/visual-2d-isometrico.md), começando pela base 2D com arte provisória. A etapa 2 (fatia de estilo) espera a aprovação dele antes da produção de arte.
- **Lote 1 no jogo antes da etapa 1 ([ADR 0005](adr/0005-lote-1-na-cena-3d.md), aceita).** Pedro aceitou o passo intermediário no merge do PR #14; a ADR caduca quando a etapa 1 da ADR 0004 sair.
- **Arte que falta para o que já está no jogo.** Ouro pela metade e vazio, posto ferido e bandeira do posto, e um tamanho maior para as unidades quando a arte delas chegar.
- **Limpar o lote 2 e pôr no jogo (quando Pedro pedir).** Os 15 originais estão em `assets/originais/lote-2/`; as notas de limpeza de cada peça estão em "Pendências de limpeza do lote 2" em [assets/ORIGEM.md](../assets/ORIGEM.md). Começar pelo ouro com pouco e vazio, que o jogo hoje imita com outras peças. Transições entre terrenos continuam por shader no Godot, sem peça de arte, a menos que fiquem ruins no jogo.
- **Originais no repositório.** Os dois lotes somam cerca de 72 MB de originais. Decidir antes do lote 3 se continuam no Git, vão para Git LFS ou ficam fora do repositório.

## Ordem recomendada

1. **Jogar no celular e no computador.** Abrir o build web num celular real e jogar uma partida inteira com mouse. Anotar desempenho, legibilidade dos humanos de cima e o que incomoda nos controles (dívidas 1 e 2 em [CURRENT_STATE.md](CURRENT_STATE.md)).
2. **Decidir onde publicar.** GitHub Pages já está pronto no workflow (só manual); itch.io é a outra opção. A decisão é do Pedro.
3. **Herói humano.** Um líder humano equivalente ao Chefe lagarto, quando Pedro mandar a referência ([domains/faccoes-e-personagens.md](domains/faccoes-e-personagens.md)).
4. **Balanceamento.** Ajustar arqueiro, xamã, chefe e o ritmo das ondas depois de partidas reais. Todos os números estão em `scripts/rules.gd`.
5. **IA lagarto com economia.** Usar a madeira que os pescadores juntam para treinar guerreiros e xamãs, em vez de ondas só por tempo.
6. **Som.** Efeitos de corte, mineração, golpe, flecha, magia e música leve.
7. **Acessibilidade.** Avaliar o que o Godot permite expor a leitores de tela e manter informação importante visível e legível.

## Ainda válidos

- Testes: ampliar o teste de fumaça conforme regras novas entrarem.
- Editor ou seleção de mapa (outras sementes, mapas desenhados à mão).
- Menu inicial e tutorial curto.

## Descartados

- ~~Vite + TypeScript no projeto Phaser~~, ~~câmera do Phaser~~, ~~dividir `game.js`~~ (decisão de 2026-12-13, ADR 0002).
- ~~Tornar visível o HUD do `index.html` e remover PNGs órfãos~~: o código Phaser saiu na migração.

## Feito

- 2026-12-13: lote 2 gerado pelo Pedro no Gemini e aprovado peça por peça; 15 originais em `assets/originais/lote-2/` e registro em `assets/ORIGEM.md`.
- 2026-12-13: pedidos de IA ajustados com as lições do lote 1 antes do lote 2 (contorno `#2a1b2e` uniforme no estilo base, base plana, sem brilhos em estrela, fundo branco, referência por peça, N-11 virou a rocha baixa).
- 2026-12-13: lote 1 limpo por script (`tools/clean_art.py`) e no jogo com câmera isométrica 2:1 ([ADR 0005](adr/0005-lote-1-na-cena-3d.md)); PR #14 na `main` (`dde7dd1`), build web verde.

- 2026-12-13: documentação viva e registro da decisão de migrar para Godot (PR #7).
- 2026-12-13: lote 1 de arte gerado com IA e aprovado por Pedro; originais e registro de origem no repositório.
- 2026-12-13: migração para Godot (PR #8) com export web, mapa grande em labirinto, arte cartoon 3D procedural, humanos contra homens-lagarto, HUD visível e minimapa ([ADR 0003](adr/0003-implementacao-godot.md)).
