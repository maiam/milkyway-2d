# Próximos passos

> Documento vivo. Reordene e risque itens conforme forem feitos ou decididos.
> Última revisão: 2026-12-13, sobre o commit `9967d28` e o lote 1 de arte.

## Em decisão

- **Visual 2D isométrico (proposto).** Se Pedro aceitar a [ADR 0004](adr/0004-visual-2d-isometrico.md), seguir as sete etapas de [plans/visual-2d-isometrico.md](plans/visual-2d-isometrico.md), começando pela base 2D com arte provisória. A etapa 2 (fatia de estilo) espera a aprovação dele antes da produção de arte.
- **Conferir os termos do Gemini.** O lote 1 foi feito no Gemini ("banana3", como Pedro informou). Falta confirmar nos termos do Google, para o plano usado, se o uso comercial é permitido e de quem é o resultado, e anotar em [`assets/ORIGEM.md`](../assets/ORIGEM.md). Sem isso, nenhuma peça deve entrar no jogo.
- **Limpar o lote 1.** Seguir as pendências por peça em [`assets/ORIGEM.md`](../assets/ORIGEM.md#pendências-de-limpeza-do-lote-1) e o passo a passo de [`assets/prompts/`](../assets/prompts/README.md#limpeza-de-cada-peça). Pode correr em paralelo com a etapa 1.
- **Ajustar os pedidos antes do lote 2.** Pôr a cor do contorno (`#2a1b2e`) no estilo base e "thick uniform outline" no enquadramento das construções, porque o contorno variou de peça para peça no lote 1. Transições entre terrenos continuam por shader no Godot, sem peça de arte, a menos que fiquem ruins no jogo.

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

- 2026-12-13: documentação viva e registro da decisão de migrar para Godot (PR #7).
- 2026-12-13: lote 1 de arte gerado com IA e aprovado por Pedro; originais e registro de origem no repositório.
- 2026-12-13: migração para Godot (PR #8) com export web, mapa grande em labirinto, arte cartoon 3D procedural, humanos contra homens-lagarto, HUD visível e minimapa ([ADR 0003](adr/0003-implementacao-godot.md)).
