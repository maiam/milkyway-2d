# Próximos passos

> Documento vivo. Reordene e risque itens conforme forem feitos ou decididos.
> Última revisão: 2026-12-13.

## Ordem recomendada

1. **Documentação viva.** Cria `docs/`, `CLAUDE.md` e aponta o README para cá. Inclui o registro da decisão de migrar para Godot.
2. **Migração para Godot com export Web** ([ADR 0002](adr/0002-migracao-para-godot-e-mundo-grande.md)). Decidida por Pedro, implementação pendente. Primeiro corte sugerido:
   - projeto Godot com export Web rodando no navegador, na horizontal, com mouse, teclado e toque;
   - mapa grande com câmera que percorre o mundo (arrastar, bordas, setas) e limites;
   - o núcleo de jogo de [domains/](domains/) reproduzido: coleta, treino, torre, ondas, vitória e derrota;
   - HUD visível desde o início (recursos, seleção, dicas, fim de partida), mantendo acessibilidade onde o Godot permitir;
   - registrar as escolhas em aberto da ADR 0002 (3D ou 2D, versão, linguagem, busca de caminho, publicação).
3. **Mundo em labirinto.** "Pintar" o mapa com árvores, rochas e ouro formando corredores e passagens, com busca de caminho e colisão entre unidades.
4. **Direção de arte.** Produzir ou obter a arte no estilo cartoon 3D estilizado descrito na ADR 0002 e trocar a arte provisória.
5. **Atualizar a documentação** (`ARCHITECTURE`, `CONVENTIONS`, `OPERATIONS`, domínios) para descrever a versão Godot e aposentar a descrição do Phaser.

## Descartados com a decisão de 2026-12-13

Estes passos faziam sentido para evoluir o código Phaser e deixam de valer com a migração:

- ~~Vite + TypeScript no projeto Phaser.~~
- ~~Câmera do Phaser no lugar da câmera em CSS.~~
- ~~Dividir `game.js` em módulos.~~

## Ainda válidos, em qualquer motor

- Tabelas de dados para todo o balanceamento (custos, vida, dano, alcance, velocidade), sem números soltos no código (dívida 10 em [CURRENT_STATE.md](CURRENT_STATE.md)).
- Testes da lógica pura (custos, coleta, combate, condição de vitória).
- Animar o saqueador como as outras unidades (dívida 9).
- Build publicada (itch.io ou outra).
- Som.

## Só se o código Phaser continuar em uso antes da migração

- Tornar o HUD visível em `index.html` e `style.css` (dívidas 1 e 2).
- Remover os PNGs órfãos de `assets/` e o trecho de `draw.py` que os gera (dívida 8).

## Feito

- 2026-12-13: documentação viva e registro da decisão de migrar para Godot (passo 1).
