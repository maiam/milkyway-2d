# Domínio: interface e controles

> Fonte de verdade: `scripts/hud.gd` (interface), `scripts/player_input.gd` (entrada), `scripts/minimap.gd`, `scripts/overlay.gd`; atalhos em `HOTKEYS` de `scripts/rules.gd`.
> Última revisão: 2026-12-13, branch `arte/lote-1-no-jogo` (vista isométrica).

## Interface na tela

Tudo visível desde o início (a dívida do HUD só para leitor de tela acabou com a migração).

| Lugar | Conteúdo |
| --- | --- |
| Alto à esquerda | Madeira, ouro, relógio da partida, contagem para o próximo ataque, objetivo |
| Alto à direita | Botões Pausar/Continuar, Recomeçar, Tela cheia |
| Alto ao centro | Avisos da partida (some quando não há aviso) |
| Baixo à esquerda | Minimapa (ver [mapa-e-camera.md](mapa-e-camera.md)) |
| Baixo ao centro | Cartas Operário, Cavaleiro, Arqueiro e Torre de vigia (nome, custo, atalho; apagadas quando falta recurso) e o botão "Exército (A)" |
| Baixo à direita | Seleção: nome, vida, facção, carga e ordem atual; para grupos, a contagem por tipo |
| Por cima de tudo | Barras de vida sobre unidades e construções feridas ou selecionadas; retângulo de seleção |
| Tela cheia | "Partida pausada", "O vale é seu!" ou "O posto caiu", com "Jogar de novo" no fim |

Sem seleção, o painel diz "Nada selecionado. Clique ou toque num operário.".

## Mouse e teclado

| Ação | Como |
| --- | --- |
| Selecionar | Clique numa unidade ou construção sua; arrastar seleciona as unidades no retângulo; Shift adiciona |
| Selecionar o exército | **A** ou botão "Exército (A)" |
| Ordem (mover, atacar, coletar, entregar) | Botão direito no alvo ou no chão; aparece um marcador |
| Comprar | **Q** operário, **W** cavaleiro, **R** arqueiro, ou clique na carta |
| Torre | **E** ou carta; clique para construir; **Esc** ou botão direito cancela |
| Câmera | Setas, borda da tela, botão do meio arrastando; roda do mouse para zoom; clique no minimapa |
| Pausa | **Espaço** |
| Limpar seleção | **Esc** (fora do posicionamento) ou clique no chão vazio |

Na vista isométrica, o posto e os veios de ouro ficam de pé acima do terreno; clicar na parte de cima deles também conta como clicar neles (`PlayerInput.pick_point`). As setas e as bordas da tela movem a vista na direção da tela.

## Toque

| Ação | Como |
| --- | --- |
| Selecionar | Toque numa unidade sua |
| Ordem | Com algo selecionado, toque no alvo ou no chão |
| Mover a câmera | Arrastar com um dedo |
| Zoom | Pinça com dois dedos |
| Comprar, torre, pausa, exército | Cartas e botões do HUD |
| Ir a um ponto | Tocar ou arrastar no minimapa |

Toques que caem sobre o HUD não viram ordens no mapa. Os eventos de mouse que o navegador simula a partir do toque são ignorados no mapa, para não duplicar ordens.

## Janela

- Abre na horizontal (1280 × 720 de base), com a interface esticando para a tela.
- No celular a resolução 3D cai para 70% para poupar a GPU.
- "Tela cheia" alterna o modo de tela cheia do navegador onde ele permite.

## Acessibilidade

A interface do Godot não chega a leitores de tela como o HTML chegava. Isso está em [CURRENT_STATE.md](../CURRENT_STATE.md) como dívida.
