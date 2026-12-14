# Milkyway 2D · Vale do Alvorecer

Protótipo solo de estratégia em tempo real feito em Godot 4.8 e jogável no navegador. Os humanos do Posto do Alvorecer enfrentam os homens-lagarto num vale grande em labirinto de árvores, rochas e veios de ouro. A missão é derrubar o Forte dos lagartos antes que eles derrubem o seu posto.

A cena é 2D isométrica. Cenário, ouro, o posto humano e as sete unidades usam a arte pintada dos lotes 1, 2 e 3 (gerada com IA para o projeto e limpa por script, ver `assets/ORIGEM.md`); forte e torre ainda são figuras 2D provisórias desenhadas por código. Sem assets de terceiros.

## Documentação

A documentação viva fica em [`docs/`](docs/PROJECT_CONTEXT.md): contexto, estado atual, arquitetura, convenções, próximos passos, decisões e regras de cada domínio do jogo. Comece por [docs/PROJECT_CONTEXT.md](docs/PROJECT_CONTEXT.md).

## Executar

Requer o [Godot 4.8-stable](https://github.com/godotengine/godot/releases/tag/4.8-stable) (versão padrão).

- **No editor:** importe `project.godot` e pressione F5.
- **Build web:** com os templates de export do 4.8 instalados, rode `tools/build_web.sh` e sirva a pasta gerada:

```sh
tools/build_web.sh
python3 -m http.server 8000 --directory build/web
```

Abra http://localhost:8000. Detalhes, teste automático e CI em [docs/OPERATIONS.md](docs/OPERATIONS.md).

## Jogar

- **Selecionar:** clique numa unidade, arraste um retângulo ou pressione **A** para selecionar o exército. Shift adiciona à seleção.
- **Ordens:** botão direito numa árvore ou veio de ouro manda operários coletar; num inimigo, ataca; no chão, move. No celular, toque no alvo depois de selecionar.
- **Comprar:** **Q** operário, **W** cavaleiro, **R** arqueiro, **E** torre de vigia (clique em terreno livre perto do posto). As cartas na parte de baixo mostram custo e atalho.
- **Câmera:** setas, bordas da tela, botão do meio ou arrastar no celular; roda do mouse ou pinça para zoom; clique no minimapa para ir até um ponto.
- **Espaço** pausa. **Esc** cancela o posicionamento ou limpa a seleção. **Tela cheia** fica no canto superior direito.
- A partir dos 38 segundos o forte manda ondas de guerreiros lagarto; da 3ª onda em diante vem um xamã junto. O Chefe lagarto guarda o forte.
