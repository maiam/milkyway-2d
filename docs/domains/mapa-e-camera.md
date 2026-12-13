# Domínio: mapa e câmera

> Fonte de verdade: `MAP_SIZE`, `MAP_SEED`, `MAZE_CELL`, `MAZE_LOOP_CHANCE`, `ROCK_THRESHOLD`, `DECOR_EDGE_CHANCE` e `DECOR_OPEN_CHANCE` em `scripts/rules.gd`; `scripts/world_map.gd`; `scripts/rts_camera.gd`; `scripts/iso.gd` (projeção isométrica); `scripts/minimap.gd`; `shaders/ground.gdshader` (chão).
> Última revisão: 2026-12-13, sobre o commit `fa0cf5d` (lote 2 no jogo, [ADR 0005](../adr/0005-lote-1-na-cena-3d.md)).

## Mapa

- 96 × 96 tiles (1 tile = 1 unidade no mundo 3D), gerado a partir da semente `alvorecer`. A mesma semente sempre dá o mesmo mapa.
- **Labirinto:** o mapa é dividido em salas de 8 × 8 tiles ligadas por um labirinto aleatório; 22% de ligações extras criam rotas alternativas. As paredes são floresta ou rocha (decidido por ruído), com bordas erodidas para não parecer grade.
- **Borda:** 2 tiles de rocha em volta do mapa.
- **Bases:** Posto do Alvorecer no sudoeste (tile 11, 84) e Forte dos lagartos no nordeste (tile 84, 11), com clareiras em volta.
- **Ouro:** 11 veios em salas abertas e alcançáveis, perto das bases e espalhados pelo meio.
- Áreas abertas que não se ligam às bases viram floresta, para não haver ilhas inalcançáveis.
- Árvore cortada vira toco, e o toco pode ser atravessado: cortar abre atalhos.
- **Enfeites:** flores, tufos, cogumelos, pedrinhas e lascas em parte dos tiles livres (16% na beira da floresta ou das rochas, 6% nas salas abertas), fora das praças das bases e da praça central. São só visuais: não bloqueiam nem mudam o caminho. O sorteio usa o próprio tile, não a semente do mapa, então incluir enfeites não muda o labirinto.

## Movimento

- Busca de caminho A* em 8 direções sobre a grade, sem cortar quinas, com o caminho suavizado.
- Unidades colidem com árvores, rochas, construções e veios, e se afastam umas das outras.
- Se uma unidade fica presa por 1 s, ela recalcula o caminho.
- Grupos andam em formação (até 4 por linha).

## Câmera

- Câmera ortográfica isométrica 2:1 ([ADR 0005](../adr/0005-lote-1-na-cena-3d.md)): inclinada 30° e girada 45°, olhando do sudeste para o noroeste do mapa. O tile (x, z) cai na tela em ((x − z) × 64, (x + z) × 32) px no zoom 1, a conta de `scripts/iso.gd`. O norte do mapa fica no alto à direita da tela.
- Zoom pela altura visível do mundo, de 5,5 a 26 tiles (começa em 13). Por volta de 8, numa tela de 720 px de altura, os sprites aparecem no tamanho em que foram pintados.
- Setas e bordas movem a vista na direção da tela; para cima e para baixo andam o dobro de chão, porque cada pixel na vertical cobre o dobro do terreno.
- Pan: setas, bordas da tela com o mouse (só depois de o mouse se mexer na janela, e desliga quando ele sai), botão do meio arrastando, ou arrastar com um dedo no celular.
- Zoom: roda do mouse (em direção ao ponteiro) ou pinça.
- A câmera fica dentro dos limites do mapa.

## Chão

- Um plano com nove texturas dos lotes 1 e 2, misturadas por duas imagens de 96 × 96 com o tipo de cada tile (`WorldMap.terrain_image` e `terrain_image_b`): quatro gramas em manchas grandes, grama escura numa faixa de até 2 tiles em volta de floresta e rocha, chão de floresta sob as árvores e tocos, grama escura acinzentada sob as rochas, praça de pedra clara em volta do posto, terra pisada em volta do forte lagarto e caminho de terra na praça central. Ruído deixa as bordas irregulares, então não há peças de transição. A lista de texturas fica em `WorldMap.GROUND_TEXTURES`.
- O plano fica 4 unidades abaixo de y = 0 e o shader desloca a textura de volta (`Iso.ground_shift`), para não cortar a parte de baixo dos sprites. Fora do mapa o chão fica verde-escuro.

## Minimapa

- No canto inferior esquerdo: terreno, construções, veios, unidades (azul para humanos, vermelho para lagartos) e o contorno da área visível, que agora é um losango. O minimapa continua quadrado (norte para cima), diferente da vista; o minimapa em losango é da etapa 7 da ADR 0004.
- Clique, arraste ou toque no minimapa move a câmera para o ponto.
- Árvores cortadas aparecem no minimapa.

## Mudanças em relação ao Phaser

O mapa fixo de 1152 × 640 px com rio e ponte e a câmera em CSS deram lugar a tudo acima. O minimapa, removido no PR #4, voltou.
