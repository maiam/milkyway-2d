# CLAUDE.md

Milkyway 2D · Vale do Alvorecer: protótipo de RTS no navegador. Hoje roda em Phaser 3 (JavaScript puro, tudo em `game.js`). A migração para Godot com export Web, mapa grande em labirinto e arte cartoon 3D já foi decidida e está pendente (`docs/adr/0002-migracao-para-godot-e-mundo-grande.md`).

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
- Números de balanceamento ficam em tabelas de dados, não soltos no código.
- Informação importante para quem joga precisa estar visível na tela, não só para leitor de tela.
- Merge em `main` só com o sim do Pedro.
- Rodar: `npm ci` e `npm start`, depois abrir http://localhost:3000. Verificar: `node --check game.js`.
