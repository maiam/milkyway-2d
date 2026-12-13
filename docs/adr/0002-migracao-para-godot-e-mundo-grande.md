# ADR 0002: Migração para Godot, mundo grande e nova direção de arte

- **Status:** aceita; implementada na branch `godot-mapa-grande` (ver [ADR 0003](0003-implementacao-godot.md))
- **Data:** 2026-12-13
- **Decidido por:** Pedro
- **Substitui:** a migração para Vite + TypeScript + câmera do Phaser proposta em [ADR 0001](0001-arquitetura-atual.md) e no NEXT_STEPS anterior

## Contexto

O protótipo atual (Phaser, JavaScript puro, mapa único de 1152 × 640 px, câmera em CSS) está descrito em [ADR 0001](0001-arquitetura-atual.md) e [CURRENT_STATE.md](../CURRENT_STATE.md). A pergunta em aberto era se o "mundo novo" seria a evolução desse mapa único ou um mundo maior. Pedro respondeu em 2026-12-13:

> Faz a migração pra Godot mas mantém rodando na web.
> Aumenta o mundo pra um mapa no estilo warcraft, starcraft.
> "Pinta" o mundo com árvores rochas e ouro num labirinto. Direacao de arte do projeto Supercell art style, stylized 3D cartoon, chunky vinyl toy proportions, exaggerated silhouettes, beveled edges, hand-painted gradients with soft matte PBR shading, clean outlines, vibrant high-contrast color palette, mobile game top-down readability.

## Decisão

1. **Motor:** o jogo passa a ser feito em Godot, no lugar do Phaser.
2. **Plataforma:** continua rodando na web (export Web do Godot), mantendo o uso em navegador de computador e celular.
3. **Mundo:** um mapa grande, no estilo dos RTS clássicos (Warcraft, StarCraft), bem maior que a tela, com câmera que percorre o mapa.
4. **Composição do mapa:** o mundo é "pintado" com árvores, rochas e ouro formando um labirinto, que define corredores, passagens e áreas de expansão.
5. **Direção de arte:** cartoon 3D estilizado (referência dele: "Supercell art style"), proporções robustas de brinquedo de vinil, silhuetas exageradas, bordas chanfradas, gradientes pintados à mão com sombreamento PBR fosco e suave, contornos limpos, paleta vibrante de alto contraste e leitura clara em vista de cima, pensada para celular.

## O que se preserva

- O núcleo de jogo descrito em [domains/](../domains/): coleta de madeira e ouro por peões, treino de peão e guarda, torre de vigia, ondas de saqueadores, vitória ao destruir o forte e derrota ao perder o posto. Mudanças de regra devem ser decididas e registradas, não acontecer por acidente na migração.
- Controles por mouse, teclado e toque, e o jogo na horizontal.
- Textos para o jogador em português do Brasil.

## Consequências

- O código Phaser atual (`game.js`, `index.html`, `style.css`, `package.json`) continua sendo o estado de hoje até a versão Godot substituí-lo. A forma de convivência (pasta separada ou substituição na mesma raiz) será registrada no PR da migração.
- Deixam de valer os passos "Vite + TypeScript" e "câmera do Phaser" do plano anterior.
- As dívidas de câmera em CSS, colisão, mapa desenhado à mão e arquivo único passam a ser resolvidas dentro da migração, não no código Phaser.
- A arte pixel art atual (Drive e `draw.py`) não serve para a nova direção; será preciso produzir ou obter arte nova.
- `CONVENTIONS.md`, `ARCHITECTURE.md`, `OPERATIONS.md` e as páginas de domínio precisam ser atualizados no PR que fizer a migração.

## Pontos a definir na implementação

Resolvidos na [ADR 0003](0003-implementacao-godot.md). Texto original mantido abaixo como registro.

Estes pontos não foram decididos por Pedro e devem ser registrados (aqui ou em nova ADR) quando forem resolvidos:

- **3D de verdade ou visual 3D em 2D:** cena 3D com câmera de cima, ou sprites pré-renderizados/estilizados em uma cena 2D. A direção de arte pede aparência 3D; a forma técnica está em aberto.
- **Versão do Godot e linguagem** (GDScript ou C#). Para web, GDScript é o caminho mais simples, porque o export Web do Godot 4 não oferece suporte a C# até onde se sabe hoje (verificar na versão escolhida).
- **Restrições do export Web**, a verificar na versão escolhida: o export Web do Godot 4 usa o renderizador Compatibility (WebGL 2), e o modo com threads exige cabeçalhos de isolamento de origem (COOP/COEP) no servidor; há opção de export sem threads.
- **Tamanho do mapa, ferramenta de edição** (TileMap, GridMap ou mapa em dados) e **busca de caminho** (por exemplo NavigationServer) para o labirinto.
- **Onde publicar** (itch.io ou outro) e como servir localmente.
- **Origem da arte nova.**
