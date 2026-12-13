# Domínio: mapa e câmera

> Fonte de verdade: `MAP_SIZE`, `MAP_SEED`, `MAZE_CELL`, `MAZE_LOOP_CHANCE` e `ROCK_THRESHOLD` em `scripts/rules.gd`; `scripts/world_map.gd`; `scripts/rts_camera.gd`; `scripts/minimap.gd`.
> Última revisão: 2026-12-13, sobre a branch `godot-mapa-grande`.

## Mapa

- 96 × 96 tiles (1 tile = 1 unidade no mundo 3D), gerado a partir da semente `alvorecer`. A mesma semente sempre dá o mesmo mapa.
- **Labirinto:** o mapa é dividido em salas de 8 × 8 tiles ligadas por um labirinto aleatório; 22% de ligações extras criam rotas alternativas. As paredes são floresta ou rocha (decidido por ruído), com bordas erodidas para não parecer grade.
- **Borda:** 2 tiles de rocha em volta do mapa.
- **Bases:** Posto do Alvorecer no sudoeste (tile 11, 84) e Forte dos lagartos no nordeste (tile 84, 11), com clareiras em volta.
- **Ouro:** 11 veios em salas abertas e alcançáveis, perto das bases e espalhados pelo meio.
- Áreas abertas que não se ligam às bases viram floresta, para não haver ilhas inalcançáveis.
- Árvore cortada vira toco, e o toco pode ser atravessado: cortar abre atalhos.

## Movimento

- Busca de caminho A* em 8 direções sobre a grade, sem cortar quinas, com o caminho suavizado.
- Unidades colidem com árvores, rochas, construções e veios, e se afastam umas das outras.
- Se uma unidade fica presa por 1 s, ela recalcula o caminho.
- Grupos andam em formação (até 4 por linha).

## Câmera

- Câmera em perspectiva inclinada a 50°, distância de 8 a 38 (começa em 24), centrada no posto.
- Pan: setas, bordas da tela com o mouse (só depois de o mouse se mexer na janela, e desliga quando ele sai), botão do meio arrastando, ou arrastar com um dedo no celular.
- Zoom: roda do mouse (em direção ao ponteiro) ou pinça.
- A câmera fica dentro dos limites do mapa.

## Minimapa

- No canto inferior esquerdo: terreno, construções, veios, unidades (azul para humanos, vermelho para lagartos) e o contorno da área visível.
- Clique, arraste ou toque no minimapa move a câmera para o ponto.
- Árvores cortadas aparecem no minimapa.

## Mudanças em relação ao Phaser

O mapa fixo de 1152 × 640 px com rio e ponte e a câmera em CSS deram lugar a tudo acima. O minimapa, removido no PR #4, voltou.
