# Changelog

Mudanças por PR, da mais recente para a mais antiga. Formato inspirado em [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/). As entradas anteriores a 2026-12-13 foram reconstruídas a partir do histórico do Git e das descrições dos PRs.

## Não lançado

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
