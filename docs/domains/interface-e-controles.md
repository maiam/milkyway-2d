# Domínio: interface e controles

> Fonte de verdade: `index.html`, `style.css` e os métodos `bindControls`, `announceMatchState`, `updateHud` e a função `bindFullscreen` em `game.js`.
> Última revisão: 2026-12-13, sobre o commit `abd1489`.

## Elementos na tela

| Grupo | Posição | Botões | Comportamento |
| --- | --- | --- | --- |
| Partida (`.view-actions`) | canto superior direito | Recomeçar (`#restart`), Pausar (`#pause`), Tela cheia (`#fullscreen`) | Recomeçar só aparece pausado ou no fim; Pausar some no fim; Tela cheia some onde o navegador não permite |
| Comandos (`.commands`) | canto inferior direito | Peão (`#worker`), Guarda (`#guard`), Torre (`#tower`) | Desabilitados se pausado, encerrado ou sem recursos; Torre fica marcada (`aria-pressed`) no modo de posicionamento |
| Câmera (`.camera`) | canto inferior esquerdo | Setas (`#pan-*`) | Só aparecem no eixo em que o mapa não cabe |

Todos os botões têm 44 × 44 px, `aria-label` e `title` em português.

## HUD textual (só leitor de tela)

O bloco `.visually-hidden` em `index.html` contém e `updateHud` atualiza a cada 0,16 s:

| Elemento | Conteúdo |
| --- | --- |
| `#wood`, `#gold`, `#pop` | Madeira, ouro e número de unidades |
| `#selection` | Nome da seleção, "N unidades selecionadas" ou "Campo de batalha" |
| `#hint` (`role="status"`) | Dica atual (`this.notice`) |
| `#overlay-title` (`role="status"`) | "Partida pausada", "O vale é seu!" ou "O posto caiu" |

Nada disso aparece na tela para quem joga. É a dívida 1 de [CURRENT_STATE.md](../CURRENT_STATE.md).

## Dicas (`notice`)

| Quando | Texto |
| --- | --- |
| Início | Selecione um peão e dê uma ordem sobre uma árvore ou um veio de ouro. |
| Ordem de coleta | Peões coletam e entregam recursos automaticamente. |
| Treino | Peão pronto para receber ordens. / Guarda pronto para receber ordens. |
| Modo torre | Escolha terreno livre na margem do seu posto. Esc cancela. |
| Torre erguida | A torre vigia e dispara automaticamente. |
| Cancelar torre | Posicionamento cancelado. |
| Onda inimiga | Saqueadores saíram do forte e avançam em direção à ponte. |

## Controles

| Entrada | Ação |
| --- | --- |
| Clique esquerdo | Seleciona unidade ou construção própria; em vazio, limpa a seleção |
| Shift + clique | Adiciona à seleção |
| Arrastar | Seleciona unidades próprias no retângulo |
| Botão direito | Dá a ordem (mover, atacar, coletar); no modo torre, cancela |
| Toque | Em unidade própria, seleciona; em outro lugar, dá a ordem |
| A | Seleciona todas as unidades próprias |
| Q / W / E | Treina peão / treina guarda / entra ou sai do modo torre |
| Esc | Cancela o modo torre |
| Espaço | Pausa ou retoma (ignorado quando o foco está num botão) |
| Setas | Movem a visão |

Clique e toque são ignorados com o jogo pausado ou encerrado.

## Tela cheia

`bindFullscreen` coloca o documento inteiro em tela cheia e tenta travar a orientação em paisagem. Falhas são ignoradas: o jogo já ocupa a viewport e gira em retrato sem precisar de tela cheia.
