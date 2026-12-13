# Origem da arte

> Documento vivo. Regra na [ADR 0004](../docs/adr/0004-visual-2d-isometrico.md#regra-de-licença-das-ferramentas-de-ia). Pedidos em [prompts/](prompts/README.md). Originais em [originais/](originais/README.md).
> Última revisão: 2026-12-13, lote 1 limpo por script e no jogo (branch `arte/lote-1-no-jogo`, [ADR 0005](../docs/adr/0005-lote-1-na-cena-3d.md)).

Uma linha por peça. O lote 1 foi aprovado por Pedro em 2026-12-13. Os originais ficam intactos em `originais/`; `tools/clean_art.py` gera a versão do jogo em `jogo/lote-1/`. Dez peças entraram no jogo no PR do lote 1, a pedido do Pedro ("Colocar o Lote 1 no jogo"); o Operário ficou de fora. Uma peça só entra no jogo depois da limpeza, com a coluna "Limpeza feita" preenchida.

**Uso pessoal, não comercial.** Em 2026-12-13 Pedro definiu o jogo como educativo e de uso pessoal ("Não eh comercial. Eh jogo educativo pra uso pessoal"). Por isso a conferência de uso comercial dos termos do Gemini deixou de ser pendência. Se um dia o jogo for vendido ou tiver fins comerciais, conferir os termos antes.

## Ferramentas usadas

| Ferramenta e modelo | Plano | Termos conferidos em | Uso comercial e propriedade do resultado |
| --- | --- | --- | --- |
| Gemini (banana3, como informado por Pedro), lote 1 | Não informado | Não conferidos (uso pessoal, não comercial) | Não se aplica enquanto o jogo for educativo e de uso pessoal; conferir antes de qualquer uso comercial |

## Peças

| ID | Arquivo | Ferramenta e modelo | Data | Semente | Pedido | Imagens de entrada | Limpeza feita | Aprovada por Pedro em |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| P-01 Operário | [P-01_operario.png](originais/lote-1/P-01_operario.png) | Gemini (banana3, como informado) | 2026-12-13 | Não informada | [personagens.md](prompts/personagens.md) P-01; a 2ª variação pediu mais chibi e o martelo fora do corpo | Não informadas | Nenhuma; não entra no jogo (referência de estilo das folhas de personagem) | 2026-12-13, 2ª variação |
| C-01 Grama 1 | [C-01_grama_1.png](originais/lote-1/C-01_grama_1.png) | Gemini (banana3, como informado) | 2026-12-13 | Não informada | [chao.md](prompts/chao.md) C-01 | Não informadas | Script: marca coberta com um pedaço da própria grama, luz igualada, emenda cruzada nas bordas, 1024 px, JPEG → `jogo/lote-1/grama_1.jpg`. Tufos em fileiras disfarçados no jogo pela mistura com a C-02 | 2026-12-13 |
| C-02 Grama 2 | [C-02_grama_2.jpg](originais/lote-1/C-02_grama_2.jpg) | Gemini (banana3, como informado) | 2026-12-13 | Não informada | [chao.md](prompts/chao.md) C-02 (adiantada do lote 2) | Não informadas | Script: luz igualada, emenda cruzada nas bordas, 512 px (o original é desse tamanho) → `jogo/lote-1/grama_2.jpg` | 2026-12-13 |
| C-05 Caminho | [C-05_caminho.png](originais/lote-1/C-05_caminho.png) | Gemini (banana3, como informado) | 2026-12-13 | Não informada | [chao.md](prompts/chao.md) C-05 | Não informadas | Script: marca coberta, luz igualada (corrige a borda de cima mais escura), emenda cruzada, 1024 px → `jogo/lote-1/caminho.jpg` | 2026-12-13 |
| N-01 Pinheiro 1 | [N-01_pinheiro_1.jpg](originais/lote-1/N-01_pinheiro_1.jpg) | Gemini (banana3, como informado) | 2026-12-13 | Não informada | [natureza.md](prompts/natureza.md) N-01 | Não informadas | Script: fundo e marca fora, contorno `#2a1b2e`, borda externa de 5 px, largura 230 px → `jogo/lote-1/pinheiro_1.png` | 2026-12-13, 3ª de três variações |
| N-04 Copa redonda 1 | [N-04_copa_redonda_1.png](originais/lote-1/N-04_copa_redonda_1.png) | Gemini (banana3, como informado) | 2026-12-13 | Não informada | [natureza.md](prompts/natureza.md) N-04 | Não informadas | Script: fundo, buracos de fundo entre os galhos e as duas marcas fora, contorno `#2a1b2e`, borda de 5 px, 280 px → `jogo/lote-1/copa_redonda_1.png`. As linhas internas ficaram legíveis no tamanho do jogo | 2026-12-13 |
| N-07 Toco | [N-07_toco.png](originais/lote-1/N-07_toco.png) | Gemini (banana3, como informado) | 2026-12-13 | Não informada | [natureza.md](prompts/natureza.md) N-07 | Não informadas | Script: fundo cinza e marca fora, contorno `#2a1b2e`, borda de 5 px, 190 px → `jogo/lote-1/toco.png`. Lascas ficaram junto | 2026-12-13 |
| N-08 Rocha 1 | [N-08_rocha_1.png](originais/lote-1/N-08_rocha_1.png) | Gemini (banana3, como informado) | 2026-12-13 | Não informada | [natureza.md](prompts/natureza.md) N-08 | Não informadas | Script: fundo e marca fora, contorno `#2a1b2e`, borda de 5 px, 230 px → `jogo/lote-1/rocha_1.png`. Sombra oval no Godot | 2026-12-13 |
| N-09 Rocha 2 | [N-09_rocha_2.png](originais/lote-1/N-09_rocha_2.png) | Gemini (banana3, como informado) | 2026-12-13 | Não informada | [natureza.md](prompts/natureza.md) N-09 (adiantada do lote 2; saiu como monte de rochas) | Não informadas | Script: fundo e marca fora, contorno `#2a1b2e`, borda de 5 px, 270 px → `jogo/lote-1/rocha_2.png`. Também é o veio vazio, maior | 2026-12-13 |
| N-12 Ouro cheio | [N-12_ouro_cheio.png](originais/lote-1/N-12_ouro_cheio.png) | Gemini (banana3, como informado) | 2026-12-13 | Não informada | [natureza.md](prompts/natureza.md) N-12, ajustado no chat para seguir a pedra da N-09 | N-09 citada como referência de estilo; se a imagem foi anexada, não foi registrado | Script: marca fora (o fundo já era transparente), contorno escuro trocado por `#2a1b2e` (o marrom mais claro das pepitas ficou), borda de 6 px, 470 px → `jogo/lote-1/ouro_cheio.png`. Também é o veio com pouco ouro, menor e espelhado | 2026-12-13, 2ª versão |
| E-01 Posto do Alvorecer | [E-01_posto_do_alvorecer.png](originais/lote-1/E-01_posto_do_alvorecer.png) | Gemini (banana3, como informado) | 2026-12-13 | Não informada | [construcoes.md](prompts/construcoes.md) E-01; mudanças da 2ª versão não registradas | Não informadas | Script: fundo e marca fora, contorno `#2a1b2e`, borda de 8 px, 768 px de largura para a base casar com 3 × 3 tiles → `jogo/lote-1/posto_do_alvorecer.png`. Sem bandeira | 2026-12-13, 2ª versão |

- **Pedido:** o ID do arquivo em `prompts/` e qualquer palavra trocada.
- **Imagens de entrada:** só arte do próprio projeto (folha aprovada, peça aprovada, render provisório), pelo ID ou caminho.
- **Limpeza feita:** fundo removido, contorno refeito, paleta reduzida, partes separadas, juntas pintadas, emenda corrigida, o que mais for.

## No jogo

Pontos do pé e tamanhos em `scripts/sprites.gd` (`Sprites.CATALOG`); como são desenhadas em [domains/arte-e-assets.md](../docs/domains/arte-e-assets.md). Ainda sem arte pintada: as sete unidades, o Forte dos lagartos, a Torre de vigia, os estados "pouco" e "vazio" do ouro (hoje variações do ouro cheio e da Rocha 2), o posto ferido e a bandeira do posto.

## Pendências de limpeza do lote 1

Notas originais da revisão; o que o script já resolveu está na coluna "Limpeza feita" acima. Continuam abertos: separar as partes do Operário (P-01) quando ele entrar, pedir a C-02 maior em PNG e fazer a bandeira do posto como sprite animado.

Notas da revisão de cada peça no chat em 2026-12-13, mais o que se vê nos arquivos. Valem para a limpeza descrita em [prompts/README.md](prompts/README.md#limpeza-de-cada-peça).

**Em todas:** a marca de canto da ferramenta (uma estrela de quatro pontas) aparece na maioria das peças e sai na limpeza. P-01 e N-12 já vêm com fundo transparente, com a marca semitransparente no canto; as outras vêm em fundo liso claro. A cor do contorno varia entre as peças e precisa ser refeita em `#2a1b2e`.

| ID | O que fazer |
| --- | --- |
| P-01 Operário | Aprovada como referência de estilo das próximas folhas de personagem. Remover a marca, separar as partes e reduzir ao quadro de 128 × 128. |
| C-01 Grama 1 | Original de 2048 px. Os tufos saem em fileiras regulares; quebrar a repetição na limpeza ou alternando com a C-02. Remover a marca. |
| C-02 Grama 2 | Só existe em JPEG de 512 px. Se der, pedir de novo em PNG e maior antes da limpeza. |
| C-05 Caminho | A borda de cima é mais escura que a de baixo: clarear antes do teste de emenda em 3 × 3. |
| N-01 Pinheiro 1 | Escolhida a 3ª de três variações (JPEG de 832 × 1248), com contorno uniforme e raízes abertas. Serve de referência para as outras árvores. |
| N-04 Copa redonda 1 | Remover as duas marcas. Muitas linhas internas na copa podem virar ruído no tamanho do jogo: conferir reduzida. |
| N-07 Toco | Remover a marca e o fundo cinza. As lascas de madeira podem virar peça separada. |
| N-08 Rocha 1 | A base arredondada pode parecer flutuar: resolver com sombra oval no Godot. |
| N-09 Rocha 2 | Monte de rochas com base no chão; a melhor para as paredes do labirinto. Remover a marca. |
| N-12 Ouro cheio | 2ª versão: a 1ª foi descartada pela pedra quente demais. A pedra agora é cinza-azulada como as rochas. O contorno das pepitas ainda é marrom: escurecer na limpeza ou manter. |
| E-01 Posto do Alvorecer | 2ª versão, com contorno mais grosso. A base de pedra em losango mostra a área ocupada e precisa casar com tiles inteiros de 128 × 64 (3 × 3). A bandeira sumiu nesta versão: entra como sprite animado separado no Godot. |
