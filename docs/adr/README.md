# Registros de decisão de arquitetura (ADR)

Cada decisão de arquitetura relevante vira um arquivo `NNNN-titulo-curto.md` nesta pasta e uma linha em [../DECISIONS.md](../DECISIONS.md).

| ADR | Título | Status |
| --- | --- | --- |
| [0001](0001-arquitetura-atual.md) | Arquitetura do protótipo Phaser | Substituída pela 0002 e 0003 |
| [0002](0002-migracao-para-godot-e-mundo-grande.md) | Migração para Godot, mundo grande e nova direção de arte | Aceita; implementada (ver 0003) |
| [0003](0003-implementacao-godot.md) | Como a migração para Godot foi implementada | Aceita |
| [0004](0004-visual-2d-isometrico.md) | Visual 2D isométrico com arte pintada | Aceita; etapa 1 feita pela 0007 |
| [0005](0005-lote-1-na-cena-3d.md) | Lote 1 no jogo com câmera isométrica na cena 3D (passo intermediário) | Substituída pela 0007 |
| [0006](0006-originais-de-arte-fora-do-git.md) | Originais de arte fora do Git a partir do lote 3 | Aceita |
| [0007](0007-cena-2d-isometrica.md) | Cena 2D isométrica (etapa 1 da 0004) | Aceita |

## Modelo

```markdown
# ADR NNNN: Título

- **Status:** proposta | aceita | substituída por NNNN
- **Data:** AAAA-MM-DD

## Contexto
O problema e as restrições.

## Decisão
O que foi decidido.

## Consequências
O que melhora, o que piora, o que precisa mudar junto.

## Alternativas consideradas
O que ficou de fora e por quê.
```
