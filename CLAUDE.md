# CLAUDE.md

Milkyway 2D · Vale do Alvorecer: protótipo de RTS em Godot 4.8 (GDScript), exportado para a web. Humanos contra homens-lagarto num mapa grande em labirinto, numa cena 2D isométrica (ADR 0007): cenário, posto e unidades pintados (unidades em `scripts/unit_look.gd`), forte e torre em figuras provisórias desenhadas por código (`scripts/figure.gd`). Decisões em `docs/adr/0002-migracao-para-godot-e-mundo-grande.md`, `docs/adr/0003-implementacao-godot.md`, `docs/adr/0004-visual-2d-isometrico.md`, `docs/adr/0005-lote-1-na-cena-3d.md` (substituída), `docs/adr/0006-originais-de-arte-fora-do-git.md` e `docs/adr/0007-cena-2d-isometrica.md`.

## Antes de mudar qualquer coisa

Leia, nesta ordem:

1. `README.md`
2. `docs/PROJECT_CONTEXT.md`
3. `docs/CURRENT_STATE.md`
4. `docs/ARCHITECTURE.md`
5. `docs/CONVENTIONS.md`
6. `docs/NEXT_STEPS.md`
7. A página do domínio afetado em `docs/domains/`
8. `docs/DECISIONS.md` e `docs/adr/` quando a mudança tocar em arquitetura ou direção do projeto

## Depois de mudar

- Atualize `docs/CURRENT_STATE.md`, `docs/NEXT_STEPS.md` e `docs/CHANGELOG.md`.
- Atualize a página do domínio afetado e, se houver decisão nova, `docs/DECISIONS.md` e uma ADR.
- Diga no PR quais documentos não precisaram mudar e por quê.

## Regras rápidas

- Código em inglês; textos para o jogador, docs e PRs em português do Brasil.
- Números de balanceamento ficam em `scripts/rules.gd`, não soltos no código.
- GDScript com tipos explícitos: o Godot 4.8 recusa variável inferida de `Variant`.
- Arte gerada por código (`scripts/figure.gd`) ou feita para o projeto, inclusive com IA pelas regras da ADR 0004 (original em `assets/originais/` nos lotes 1 e 2 e no Drive do Pedro do lote 3 em diante, pela ADR 0006; versão limpa em `assets/jogo/` por `tools/clean_art.py`, registro em `assets/ORIGEM.md`); nada de asset de terceiros nem cópia de personagens de outros jogos.
- Informação importante para quem joga precisa estar visível na tela.
- Merge em `main` só com o sim do Pedro. Publicar (GitHub Pages ou outro) também.
- Verificar: `godot --headless --import` e `godot --headless --script res://tests/smoke_test.gd` (deve imprimir `SMOKE OK`). Build web: `tools/build_web.sh`. Detalhes em `docs/OPERATIONS.md`.
