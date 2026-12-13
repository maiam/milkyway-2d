# ADR 0001: Arquitetura atual do protótipo

- **Status:** substituída pelas [ADR 0002](0002-migracao-para-godot-e-mundo-grande.md) e [ADR 0003](0003-implementacao-godot.md); o código Phaser saiu do repositório na migração (último commit com ele: `abcb70a`)
- **Data do registro:** 2026-12-13
- **Decisão original:** PR #1 (2026-12-11), ajustada nos PRs #3, #4 e #6

## Contexto

O Vale do Alvorecer nasceu como um protótipo rápido de RTS para o navegador. A prioridade era ter uma partida jogável de ponta a ponta, com coleta, treino, construção e combate, e iterar na arte e nos controles em poucos PRs. Esta ADR registra a arquitetura que saiu disso, para que futuras mudanças partam de uma base descrita.

## Decisão

1. **Phaser 3.90 como motor**, com renderizador `CANVAS`, `pixelArt: true` e áudio desligado.
2. **JavaScript puro, sem build.** `index.html` carrega o Phaser de `node_modules` como script global e `game.js` como módulo ES. O servidor de desenvolvimento é `python3 -m http.server`.
3. **Uma cena (`Valley`) em um arquivo (`game.js`)** contendo dados, mapa, entrada, simulação, IA, efeitos e HUD.
4. **Entidades como objetos simples** em uma lista (`this.entities`), diferenciadas por `kind` e `side`, cada uma com uma imagem Phaser. Sem física do Phaser e sem sistema de componentes.
5. **Mapa fixo de 1152 × 640 px**, desenhado por código em uma textura canvas (`makeTerrain`). O rio e a ponte são descritos por constantes (`BRIDGE`, `BANK_LEFT`, `BANK_RIGHT`) usadas tanto no desenho quanto no movimento.
6. **Câmera em CSS.** O canvas tem o tamanho do mundo e é ampliado e enquadrado por CSS (`object-fit: cover`, `--map-zoom`, `--map-position`). O código replica essa transformação em `mapView` para converter o ponteiro.
7. **Interface em HTML sobre o canvas**: botões de comando, partida e câmera em DOM; informações textuais em um bloco para leitores de tela.

## Consequências

Positivas:

- Zero configuração: basta `npm ci` e `npm start`.
- Fácil de ler de cima a baixo; iterações rápidas de arte e controles.
- Botões em HTML ganham foco, teclado e rótulos acessíveis sem trabalho extra.

Negativas (detalhadas em [CURRENT_STATE.md](../CURRENT_STATE.md)):

- Não escala para um mundo maior: câmera em CSS, mapa desenhado à mão e travessia fixa pela ponte.
- Sem tipos, testes nem build publicável; diferente do padrão dos outros jogos do autor (TypeScript, Vite, itch.io).
- Números de balanceamento espalhados no código.
- A câmera em CSS amplia pixels já renderizados e obriga a manter `style.css` e `mapView` sincronizados.

## Alternativas consideradas para o futuro

A primeira proposta foi manter o Phaser e migrar para Vite + TypeScript, câmera do Phaser e módulos por domínio. Em 2026-12-13 Pedro decidiu outro caminho: migrar para Godot na web, com mundo grande. Ver [ADR 0002](0002-migracao-para-godot-e-mundo-grande.md).
