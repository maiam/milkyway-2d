# Estado atual

> Documento vivo. Atualize a cada PR que mude comportamento, estrutura ou dívidas.
> Última revisão: 2026-12-13, sobre o commit `abd1489` (PR #6).

## Resumo

Protótipo jogável de ponta a ponta: a partida começa, a economia roda, o jogador treina unidades, constrói torres, enfrenta ondas de saqueadores e a partida termina em vitória ou derrota, com pausa e reinício. Todo o jogo está em um único arquivo, `game.js` (703 linhas), em JavaScript puro sobre Phaser 3.90, servido como arquivos estáticos.

## Decisão que muda este estado

Em 2026-12-13 Pedro decidiu migrar o jogo para Godot rodando na web, com mapa grande em labirinto e nova direção de arte ([ADR 0002](adr/0002-migracao-para-godot-e-mundo-grande.md)). A migração ainda não começou neste repositório. Tudo abaixo descreve o protótipo Phaser, que é o que roda hoje e serve de especificação do comportamento para a migração.

## O que funciona

| Área | Estado | Detalhe |
| --- | --- | --- |
| Partida | Funciona | Início, pausa (Espaço ou botão), reinício, vitória e derrota. Ver [domains/partida-e-inimigo.md](domains/partida-e-inimigo.md) |
| Economia | Funciona | Peões coletam madeira e ouro e entregam no posto. Ver [domains/economia.md](domains/economia.md) |
| Unidades | Funciona | Peão, guarda e saqueador, com mover, atacar e coletar. Ver [domains/unidades-e-combate.md](domains/unidades-e-combate.md) |
| Construções | Funciona | Posto, Forte rival e torres erguidas pelo jogador. Ver [domains/construcoes.md](domains/construcoes.md) |
| Mapa | Funciona | Mapa fixo com rio e ponte, terreno desenhado em tempo de execução. Ver [domains/mapa-e-camera.md](domains/mapa-e-camera.md) |
| Controles | Funciona | Mouse, teclado e toque, retrato girado para horizontal, tela cheia. Ver [domains/interface-e-controles.md](domains/interface-e-controles.md) |
| Arte | Funciona | Sprites animados do peão e do guarda, recursos com estados de corte e esgotamento. Ver [domains/arte-e-assets.md](domains/arte-e-assets.md) |

## O que não existe

- Documentação além do README (esta pasta `docs/` é a primeira).
- Testes automatizados, lint, CI.
- Build e empacotamento: o jogo depende de `node_modules/` servido por `python3 -m http.server`.
- Publicação (itch.io ou outra).
- Som (o Phaser é iniciado com `audio: {noAudio: true}`).
- Salvamento, configurações, menu inicial, tutorial além das dicas de texto.

## Dívidas técnicas e inconsistências conhecidas

Ordenadas por impacto para quem joga. Com a migração para Godot, a maioria delas deixa de ser corrigida no código Phaser e passa a ser cuidado da versão nova; ver [NEXT_STEPS.md](NEXT_STEPS.md).

1. **HUD invisível para quem joga.** Desde o PR #4, recursos (madeira, ouro, unidades), seleção, dicas (`#hint`) e a mensagem de vitória, derrota ou pausa (`#overlay-title`) ficam dentro de `.visually-hidden` em `index.html`. Só leitores de tela recebem essas informações. Quem joga vê apenas os botões, que ficam desabilitados sem explicar o motivo, e não vê quando a partida termina, exceto pelo botão de recomeçar que aparece.
2. **Minimapa removido sem registro.** O PR #4 removeu o `<canvas id="map">` (minimapa) junto com o painel inferior. A descrição do PR não menciona a remoção. Não está claro se foi intencional.
3. **Câmera feita em CSS.** O canvas tem tamanho fixo (1152 × 640) e é ampliado por `object-fit: cover` mais `transform: scale(1.5)` com `image-rendering: pixelated`. A câmera do Phaser não é usada. Consequências: imagem borrada ou serrilhada em telas grandes, conversão manual de coordenadas do ponteiro (`pointerOn` e `mapView`) e mover a visão só por botões ou setas (sem arrastar, sem borda da tela).
4. **Sem colisão entre unidades.** Unidades se sobrepõem livremente. Só o rio bloqueia, por meio de constantes fixas (`BRIDGE`, `BANK_LEFT`, `BANK_RIGHT`). Não há busca de caminho: a travessia é feita indo até a ponte.
5. **Tudo em um arquivo.** `game.js` mistura dados de balanceamento, desenho do terreno, entrada, simulação, IA e HUD em uma única cena (`Valley`). Isso dificulta testar e crescer o mapa.
6. **Sem TypeScript e sem build**, diferente dos outros jogos Phaser do autor.
7. **Phaser global.** `index.html` carrega `node_modules/phaser/dist/phaser.min.js` como script clássico, e `game.js` é um módulo que usa `Phaser` global, sem `import`.
8. **Assets órfãos.** `assets/draw.py` gera 10 PNGs que o jogo não carrega mais: `worker-0..2.png`, `guard-0..2.png`, `tree-0..2.png` e `gold.png`. Rodar o script também sobrescreve os PNGs ainda usados (posto, forte, torre, grama, saqueador); não foi verificado se o resultado é idêntico aos arquivos atuais.
9. **Saqueador sem animação.** Peão e guarda usam folhas animadas; o saqueador ainda alterna três quadros estáticos (`raider-0..2.png`) desenhados pelo script.
10. **Números mágicos.** Velocidades, danos, alcances, recargas e posições do mapa estão espalhados como literais em `game.js` (ver [domains/](domains/) para a tabela de cada um).

## Verificação feita nesta revisão

- Leitura completa de `game.js`, `index.html`, `style.css`, `package.json`, `README.md`, `assets/draw.py` e das descrições dos PRs #1 a #6.
- Nenhum teste de navegador foi rodado nesta revisão. As descrições dos PRs anteriores registram verificação manual no Chromium.
