# Milkyway 2D · Vale do Alvorecer

Protótipo solo de estratégia em tempo real em Phaser 3. A missão é tomar o forte rival e defender o Posto do Alvorecer. A arte original usa PNGs RGBA e nearest-neighbor no mapa.

## Documentação

A documentação viva do projeto fica em [`docs/`](docs/PROJECT_CONTEXT.md): contexto, estado atual, arquitetura, convenções, próximos passos, decisões e regras de cada domínio do jogo. Comece por [docs/PROJECT_CONTEXT.md](docs/PROJECT_CONTEXT.md). A migração para Godot já foi decidida e está registrada em [docs/adr/0002-migracao-para-godot-e-mundo-grande.md](docs/adr/0002-migracao-para-godot-e-mundo-grande.md).

## Executar

Requer Node.js e Python 3.

```sh
npm ci
npm start
```

Abra http://localhost:3000.

## Jogar

- Clique em uma unidade, arraste para selecionar várias ou pressione **A** para selecionar todas as suas unidades móveis.
- Use o botão direito para mover, atacar ou mandar um peão coletar madeira e ouro. Em uma tela de toque, toque no alvo ou terreno depois de selecionar uma unidade.
- **Q** treina um peão, **W** treina um guarda e **E** inicia o posicionamento de uma torre. Clique em terreno livre na sua margem para construir. **Esc** cancela o posicionamento.
- Use os botões ou as teclas de seta para mover a visão quando parte do mapa estiver fora da tela.
- A ponte liga as duas margens. As torres atacam automaticamente e o forte rival envia grupos de saqueadores.
- **Espaço** pausa ou retoma a partida. O jogo abre na horizontal e ocupa toda a área do navegador. Onde disponível, **Tela cheia** também oculta a interface do navegador.

Os sprites estão em `assets/`. Para regenerar os PNGs, execute `python3 assets/draw.py` com Pillow instalado.


Os sprites do peão em `assets/lenhador/` vêm da [pasta Peão no Drive](https://drive.google.com/drive/folders/15cY2W6lAAWajcUbXLlbruu6dDREiR9Aj). As folhas foram recortadas em quadros RGBA de 64 × 64 px e alinhadas pelo ponto de apoio dos pés.

As artes dos recursos em `assets/recursos/` vêm das pastas [Árvores](https://drive.google.com/drive/folders/1-QHL2Ny6S5Gta1BLck2Brki-zS8MgsGA) e [Ouro](https://drive.google.com/drive/folders/1i8_UNdqiXVUiQ5uKYOh8QI1uabUGo4JL) do Drive. Bétulas e pinheiros deixam tocos após o corte. As jazidas ficam menores à medida que o ouro acaba.

As animações do guarda em `assets/guerreiro/` usam as folhas do guerreiro azul da [pasta milkyway-2d no Drive](https://drive.google.com/drive/folders/1DAkZnj1Aczc9FxUSycASOfGaXuTcBn1u), com quadros de repouso, caminhada e ataque de espada.
