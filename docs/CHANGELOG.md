# Changelog

Mudanças por PR, da mais recente para a mais antiga. Formato inspirado em [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/). As entradas anteriores a 2026-12-13 foram reconstruídas a partir do histórico do Git e das descrições dos PRs.

## Não lançado

### Praça do posto no celular

- Corrigido: no iPhone a praça de pedra em volta do posto aparecia como uma mancha lilás lisa. O shader do chão lia 11 texturas, uma por sampler; o WebGL 2 do celular tem 16 unidades de textura e o renderizador Compatibility do Godot guarda as 8 de cima para ele, então a praça (10ª unidade) lia o mapa de normais padrão do Godot, que é lilás. No computador há 32 unidades e o erro não aparecia.
- As nove texturas pintadas do chão agora vão ao shader como um só `Texture2DArray` (`WorldMap.GROUND_LAYERS` e `WorldMap.ground_layers()`, camadas `L_*` em `shaders/ground.gdshader`); o shader passou de 11 para 3 texturas próprias. A aparência no computador não mudou.
- Teste de fumaça: 31 checagens (shader do chão com no máximo 7 texturas próprias; as nove camadas montadas, com a praça em pedra).
- Docs: DECISIONS e NEXT_STEPS com os PRs #23 e #25 já na `main` e os originais do lote 3 já no Drive.

### Plano de progressão de RTS (só docs)

- [plans/progressao-rts.md](plans/progressao-rts.md) (novo): lacunas do jogo frente às convenções do gênero (Warcraft II/III e StarCraft I/II), ordem de dez mecânicas, prédios e unidades propostos com nomes originais para humanos e homens-lagarto, e lotes de arte 4 a 10.
- NEXT_STEPS, DECISIONS, CURRENT_STATE e o plano visual apontam para o plano novo. Nenhum código mudou.

### Lote 3 no jogo (personagens)

- As sete unidades trocam as figuras desenhadas por código pelas folhas pintadas: Operário (P-01), Arqueiro (P-03) e Cavaleiro (P-02); Guerreiro (P-05), Pescador (P-04, operário dos lagartos), Xamã (P-06) e Chefe lagarto (P-07, 1,3 vez maior).
- `scripts/unit_look.gd` (novo): mostra a vista de frente ou de costas, vira as duas por `Sprite2D.flip_h` (`Sprites.set_flip`) e desenha madeira ou ouro nas costas. `scripts/figure.gd` fica só com forte e torre.
- Golpe sem arma separada: o corpo se inclina para trás e avança no ataque; balanço e achatado do passo continuam.
- `tools/clean_art.py`: limpa folha de personagem (corta as duas vistas, tira fundo, buracos e marca, refaz o contorno `#2a1b2e`, espelha as costas e acha o pé); pula com aviso a peça cujo original não está na máquina; aceita `--originais DIR` e `--lote lote-N`.
- `assets/ORIGEM.md`: linhas P-02 a P-07 com o caminho no Drive, Gemini do lote 3 nas ferramentas e a limpeza da P-01.
- Teste de fumaça: 29 checagens (unidades com folhas pintadas, costas e espelho).
- Capturas `docs/capturas/lote-3-*.jpg`; docs vivos e domínios atualizados.

### Pedidos do lote 3 (personagens)

- `assets/prompts/personagens.md` revisto antes do lote 3: os dois pés no chão e as duas vistas na mesma linha, arma na mão direita e escudo ou segundo item na esquerda, longe do rosto; cesto do Pescador na cintura (o jogo desenha a carga nas costas); fumaça do Xamã pintada, sem brilho; arqueiro com faixa azul; emblema simples no escudo do Cavaleiro; negativo de personagem com `floating, tiptoe, weapon touching the face, different outfits between views`.
- Ordem do lote 3 com o porquê e a referência de cada peça (P-01; Guerreiro lagarto para os outros lagartos) e a linha de referência pronta para colar.
- Registrado que a vista de costas da folha (como a P-01) olha para cima e à esquerda e precisa ser espelhada quando entrar no jogo, porque `Entity.face` espelha as duas vistas juntas.
- `assets/prompts/README.md`: lições do lote 2 (uma conversa do Gemini por peça; contorno marrom ou verde corrigido na limpeza) e ordem de produção atualizada.
- Docs vivos: NEXT_STEPS e DECISIONS deixam de tratar o merge do PR #22 como pendente; CURRENT_STATE e o plano com o andamento da etapa 4.

### Cena 2D isométrica

- [ADR 0007](adr/0007-cena-2d-isometrica.md): por escolha do Pedro ("Cena 2D"), o jogo troca a cena 3D por uma cena `Node2D` isométrica 2:1 antes da arte das unidades. A [ADR 0004](adr/0004-visual-2d-isometrico.md) passa a aceita e a [ADR 0005](adr/0005-lote-1-na-cena-3d.md) fica substituída.
- `Camera2D` (`scripts/rts_camera.gd`) com pan, zoom, bordas e conversão tela ↔ mapa; `scripts/iso.gd` faz a conta do tile 128 × 64.
- Mapa em blocos de `Sprite2D` com ordenação por Y; sombras e enfeites numa camada plana; chão por shader `canvas_item` (`shaders/ground.gdshader`) com as mesmas transições.
- Unidades, forte e torre viram figuras 2D provisórias desenhadas por código (`scripts/figure.gd`), com contorno `#2a1b2e`, cor do time, balanço, golpe, carga e rachaduras ao levar dano. Efeitos (marcador, tiros, poeira, queda de árvore, morte, fantasma da torre) também em 2D.
- Saem `scripts/art.gd` e os shaders 3D (toon, contorno, sombra, sprite) e o `WorldEnvironment`.
- Seleção por toque e clique confere unidades e construções pela caixa na tela, a da frente primeiro.
- Teste de fumaça: 28 checagens (ida e volta tela ↔ mapa com a câmera, ordenação por Y).
- `tools/preview.sh` aceita `MW_DEMO=1` (torre, cavaleiro, arqueiro e lagartos perto do posto, para capturas).
- Capturas novas `docs/capturas/cena-2d-*.jpg`; regras e domínios atualizados.

### Originais de arte fora do Git a partir do lote 3

- [ADR 0006](adr/0006-originais-de-arte-fora-do-git.md): por escolha do Pedro, os originais do lote 3 em diante ficam no Google Drive dele (`milkyway-2d/originais-arte/lote-N/`); os lotes 1 e 2 continuam no repositório. O registro de cada peça segue em `assets/ORIGEM.md`, com o caminho no Drive pelo nome e sem link.
- `.gitignore` deixa fora do Git `assets/originais/lote-*/`, menos os lotes 1 e 2, para que os originais baixados do Drive para a limpeza não entrem por engano.
- Convenção registrada em `assets/ORIGEM.md`, `assets/originais/README.md`, `CLAUDE.md`, [CONVENTIONS](CONVENTIONS.md), [OPERATIONS](OPERATIONS.md), [ARCHITECTURE](ARCHITECTURE.md), [domains/arte-e-assets.md](domains/arte-e-assets.md), [DECISIONS](DECISIONS.md), [CURRENT_STATE](CURRENT_STATE.md) e [NEXT_STEPS](NEXT_STEPS.md).

### Revisão de docs: ADR 0004, ferramenta de IA e capturas

- ADR 0004 passa a "parcialmente aceita": a arte com IA e limpeza está em uso desde o lote 1; a troca da cena 3D por `Node2D` continua proposta ([ADR 0004](adr/0004-visual-2d-isometrico.md), [índice](adr/README.md), [DECISIONS](DECISIONS.md), `CLAUDE.md`, [PROJECT_CONTEXT](PROJECT_CONTEXT.md), [domains/arte-e-assets.md](domains/arte-e-assets.md)).
- Regra de licença da IA, plano e DECISIONS registram o Gemini como ferramenta dos lotes 1 e 2 e que os termos de uso comercial só precisam ser conferidos se o jogo deixar de ser de uso pessoal. Sai das perguntas em aberto; entram a escolha entre cena 2D e cena 3D com sprites e onde guardar os originais a partir do lote 3.
- Plano ganha a seção "Andamento" com a ordem real das etapas.
- `docs/capturas/.gdignore`: o Godot deixa de importar as capturas e de criar `.import` soltos; `.gitignore` também ignora `docs/capturas/*.import`. Resolve a dívida 14 que o lote 2 tinha registrado.

### Lote 2 no jogo

- `tools/clean_art.py` limpa os 15 originais do lote 2 para `assets/jogo/lote-2/`, junto com o lote 1 (que sai idêntico, menos a N-04). Novidades do script: contorno marrom ou verde da borda das árvores trocado por `#2a1b2e`, variações na escala da peça de referência, a folha N-15 cortada em dez enfeites e um método de chão para texturas que já emendam (estrela de canto apagada, bordas suavizadas).
- Árvores sorteiam entre três pinheiros (N-01 a N-03) e três copas redondas (N-04 a N-06); rochas entre N-08 a N-11. Sempre o mesmo sorteio para o mesmo mapa.
- O veio de ouro troca o desenho no lugar: cheio (N-12), com pouco (N-13) e vazio (N-14). Saem o ouro menor espelhado e a Rocha 2 maior que faziam esse papel.
- Enfeites da N-15 (flores, tufos, cogumelos, pedrinhas, lascas) em parte do chão livre, mais na beira da floresta e das rochas, fora das praças (`DECOR_EDGE_CHANCE` e `DECOR_OPEN_CHANCE` em `scripts/rules.gd`). Só visuais.
- Chão com nove texturas: quatro gramas em manchas, grama escura em volta de floresta e rocha, chão de floresta sob as árvores, praça de pedra clara em volta do posto, terra pisada em volta do forte, caminho na praça central (`shaders/ground.gdshader`, `WorldMap.GROUND_TEXTURES`).
- A queda de árvore usa a mesma espécie desenhada no tile.
- Teste de fumaça com 26 checagens (enfeites só em chão livre e os três desenhos do ouro).
- Capturas em `docs/capturas/lote-2-*.jpg`.

### Originais do lote 2

- 15 peças geradas pelo Pedro no Gemini e aprovadas por ele em 2026-12-13, sem limpeza, em `assets/originais/lote-2/` (fora do build pelo `.gdignore`): N-02, N-03, N-05, N-06, N-10, N-11, N-13, N-14, N-15, C-03, C-04, C-06, C-07, C-08, C-09.
- `assets/ORIGEM.md`: uma linha por peça do lote 2, ferramenta do lote 2 e "Pendências de limpeza do lote 2".
- Corrige a situação da decisão dos pedidos do lote 2 para vigente ([DECISIONS](DECISIONS.md)) e o número do PR abaixo.

### Pedidos de arte para o lote 2 (PR #17, `5291d7c`)

- Estilo base passa a pedir `thick uniform dark plum outline (#2a1b2e) on every outer edge` e só realces pintados, sem estrelas; negativo ganha `sparkles, star shapes, ... brown outlines, colored outlines, thin outlines`.
- Fundo branco liso em todos os enquadramentos (era cinza-claro), e dica de uso do Gemini por conversa.
- Natureza: base plana apoiada no chão, raízes abertas nas árvores, escala pela área em tiles, coluna "Referência" com a peça do lote 1 a anexar. N-12 reescrita como a 2ª versão aprovada (pedra cinza-azulada, sem brilhos); N-13 e N-14 pedem a mesma pedra e o mesmo tamanho da N-12.
- N-09 registrada como o monte de rochas que saiu no lote 1; N-11 passa a ser a rocha baixa que faltou.
- Chão: tufos de grama ao acaso, coluna "Referência", praça humana com a pedra do Posto.
- Construções: base de pedra em losango que casa com tiles inteiros, contorno tão grosso quanto o da natureza, bandeiras fora (sprite animado no Godot).
- Seção "Lições do lote 1" e ordem do lote 2 em `assets/prompts/README.md`.

### Finalidade do jogo

- Registra que o jogo é educativo, de uso pessoal e sem fins comerciais, por decisão do Pedro. A conferência de uso comercial dos termos do Gemini sai das pendências ([PROJECT_CONTEXT](PROJECT_CONTEXT.md), [DECISIONS](DECISIONS.md), `assets/ORIGEM.md`).

### Lote 1 no jogo (PR #14, `dde7dd1`)

- Câmera ortográfica isométrica 2:1 no lugar da perspectiva a 50°: um tile vira o losango de 128 × 64 px do plano no zoom 1 (`scripts/iso.gd`). Zoom de 5,5 a 26 tiles de altura; setas e bordas andam na direção da tela.
- Árvores (pinheiro e copa redonda), tocos, rochas (duas peças), ouro e o Posto do Alvorecer viram sprites pintados do lote 1 (`scripts/sprites.gd`, `shaders/sprite.gdshader`), com espelho, tamanho e tom variados e sombra oval no chão.
- Chão com as texturas de grama 1, grama 2 e caminho, misturadas por terreno com bordas irregulares (`shaders/ground.gdshader`).
- `tools/clean_art.py` gera `assets/jogo/lote-1/` a partir dos originais, que não mudam; a limpeza de cada peça está em `assets/ORIGEM.md`.
- Clicar na parte de cima do posto ou de um veio de ouro também os seleciona ou dá a ordem.
- Luz do shader toon vem do alto à esquerda da tela, como nos sprites.
- Unidades, forte, torre e efeitos continuam 3D procedural. A folha do Operário não entra.
- `tools/preview.sh` usa `MW_ZOOM` no lugar de `MW_DISTANCE`.
- Teste de fumaça com 24 checagens (3 novas da vista isométrica e dos sprites).
- [ADR 0005](adr/0005-lote-1-na-cena-3d.md) registra o passo intermediário antes da etapa 1 da ADR 0004.

### Arte

- `assets/ORIGEM.md` registra a ferramenta do lote 1: Gemini ("banana3", como Pedro informou). Os termos de uso comercial ficam a confirmar.
- Originais do lote 1, gerados com IA e aprovados por Pedro em 2026-12-13, em `assets/originais/lote-1/`: P-01 Operário, C-01 Grama 1, C-02 Grama 2, C-05 Caminho, N-01 Pinheiro 1, N-04 Copa redonda 1, N-07 Toco, N-08 Rocha 1, N-09 Rocha 2, N-12 Ouro cheio e E-01 Posto do Alvorecer. C-02 e N-09 vieram adiantadas do lote 2. Os arquivos estão como a ferramenta entregou, sem limpeza, e a pasta tem `.gdignore`, então não entram no build.
- `assets/ORIGEM.md` ganha uma linha por peça e as pendências de limpeza de cada uma. A ferramenta de IA usada ainda não foi informada.

### Documentação

- Pedidos de arte para IA em `assets/prompts/`: estilo base, negativo, sintaxe por tipo de ferramenta, tamanhos, lista de cerca de 50 peças em seis lotes (o primeiro é a fatia de estilo da etapa 2), um pedido pronto por peça e o passo a passo da limpeza. Registro de origem em `assets/ORIGEM.md`, ainda sem peças. O pedido não cita o estúdio que aparecia na direção da ADR 0002, pela regra da ADR 0004.
- Propõe a troca do visual 3D procedural por 2D isométrico com arte pintada ([ADR 0004](adr/0004-visual-2d-isometrico.md), proposta) e registra o plano em sete etapas, com guia de estilo e lista de peças de arte ([plans/visual-2d-isometrico.md](plans/visual-2d-isometrico.md)). Arte final gerada com IA e limpa à mão, por escolha do Pedro, com regras de consistência e de licença.
- Atualiza a documentação viva depois do merge do PR #8: referências à branch viram o commit `ac13281`, ADR 0003 marcada como aprovada e o build web na `main` registrado como verificado no CI.

## 2026-12-13

### PR #8: Migra o jogo para Godot com mapa grande em labirinto e humanos contra homens-lagarto

- O jogo passa a ser um projeto Godot 4.8 em GDScript, com export web sem threads ([ADR 0003](adr/0003-implementacao-godot.md)).
- Mapa de 96 × 96 tiles gerado por semente, em labirinto de árvores, rochas e 11 veios de ouro; cortar árvores abre caminhos.
- Humanos contra homens-lagarto: Operário, Cavaleiro e Arqueiro contra Pescador, Guerreiro, Xamã e Chefe lagarto ([domains/faccoes-e-personagens.md](domains/faccoes-e-personagens.md)).
- Arte cartoon 3D gerada por código, com shader toon e contorno; nenhum asset de terceiros.
- Câmera de RTS com pan, zoom, bordas da tela, arrastar e pinça; minimapa clicável de volta.
- Busca de caminho A*, colisão com o terreno e entre unidades, formação de grupo.
- HUD sempre visível: recursos, relógio, próximo ataque, objetivo, avisos, cartas com custo e atalho, seleção, pausa e fim de partida.
- Novas regras: arqueiro comprável (**R**), xamã nas ondas a partir da 3ª, chefe que guarda o forte, torre a até 14 tiles do posto, operário que procura o próximo recurso por perto.
- Teste de fumaça das regras (`tests/smoke_test.gd`), `tools/build_web.sh`, `tools/preview.sh` e CI do build web (publicação só manual).
- Removidos `game.js`, `index.html`, `style.css`, `package.json`, `package-lock.json` e `assets/` do Phaser (histórico até `abcb70a`).
- Documentação viva atualizada para a versão Godot; ADR 0002 marcada como implementada, ADR 0001 como substituída.

### PR #7: Documentação viva

- Cria a documentação viva em `docs/`: contexto, estado atual, arquitetura, convenções, próximos passos, decisões, operações, ADR 0001 e documentos por domínio.
- Registra a decisão de migrar para Godot rodando na web, com mapa grande em labirinto e direção de arte cartoon 3D (ADR 0002, implementação pendente).
- Adiciona `CLAUDE.md` com a ordem de leitura para agentes.
- README passa a apontar para `docs/`.
- Nenhuma mudança de código ou asset.

## 2026-12-11

### PR #6: Abre o jogo na horizontal com zoom de 50%

- O jogo ocupa toda a área do navegador e abre na horizontal desde o início (retrato é girado por CSS).
- Mapa, personagens e construções ampliados em 50% (`mapZoom = 1.5`), com pan e seleção por toque ajustados à escala.
- Botão de tela cheia nativa mantido onde o navegador permite.

### PR #5: Adiciona as animações do guerreiro com espada

- O guarda usa as folhas do guerreiro azul do Drive: repouso, caminhada e ataque de espada.
- Novo retrato no botão de treinar guarda.

### PR #4: Atualiza as artes dos recursos e simplifica a interface

- Bétulas, pinheiros e jazidas de ouro do Drive, com estados de queda, toco e esgotamento.
- O mapa passa a ocupar toda a área do jogo, com botões sobrepostos; setas de câmera só aparecem nos eixos em que o mapa não cabe.
- Removidos o cabeçalho, o painel inferior, o minimapa e a barra de atalhos. Recursos, seleção, dicas e mensagens de fim de partida passaram para um bloco visível só para leitores de tela (ver dívida 1 em [CURRENT_STATE.md](CURRENT_STATE.md)).

### PR #3: Adiciona tela cheia horizontal e animação de transporte de ouro

- Botão de tela cheia com tentativa de travar a orientação horizontal; rotação por CSS quando o navegador não permite.
- Seleção por toque na tela girada.
- Animação do peão carregando ouro.

### PR #2: Integra os sprites animados do lenhador

- O peão usa as folhas do lenhador azul do Drive: repouso, caminhada, corte e transporte de toras.
- Retrato no botão de treinar peão; origem das folhas documentada no README.

### PR #1: Adiciona o protótipo RTS Vale do Alvorecer

- Partida solo em Phaser 3 com coleta, treinamento, construção de torres e combate.
- Sprites originais gerados por `assets/draw.py` e instruções de execução local.

## 2026-12-10

- Commit inicial do repositório.
