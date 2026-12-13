# Changelog

Mudanças por PR, da mais recente para a mais antiga. Formato inspirado em [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/). As entradas anteriores a 2026-12-13 foram reconstruídas a partir do histórico do Git e das descrições dos PRs.

## Não lançado

### Documentação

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
