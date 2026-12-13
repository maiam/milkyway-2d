# Origem da arte

> Documento vivo. Regra na [ADR 0004](../docs/adr/0004-visual-2d-isometrico.md#regra-de-licença-das-ferramentas-de-ia). Pedidos em [prompts/](prompts/README.md). Originais em [originais/](originais/README.md).
> Última revisão: 2026-12-13, originais do lote 3 em diante no Drive ([ADR 0006](../docs/adr/0006-originais-de-arte-fora-do-git.md)); lote 2 no jogo desde o PR #19; lote 1 desde o PR #14 ([ADR 0005](../docs/adr/0005-lote-1-na-cena-3d.md)).

Uma linha por peça. O lote 1 foi aprovado por Pedro em 2026-12-13. Os originais ficam intactos em `originais/`; `tools/clean_art.py` gera a versão do jogo em `jogo/lote-1/`. Dez peças entraram no jogo no PR do lote 1, a pedido do Pedro ("Colocar o Lote 1 no jogo"); o Operário ficou de fora. Uma peça só entra no jogo depois da limpeza, com a coluna "Limpeza feita" preenchida. O lote 2 (15 peças de chão e natureza) foi aprovado por Pedro em 2026-12-13, peça por peça no chat; os originais estão em `originais/lote-2/`, e as 15 peças entraram no jogo a pedido do Pedro ("Colocar o Lote 2 no jogo"), limpas pelo mesmo script em `jogo/lote-2/`.

**Onde ficam os originais.** Lotes 1 e 2: no repositório, em `originais/lote-1/` e `originais/lote-2/`, com link na coluna "Arquivo". Do lote 3 em diante: no Google Drive do Pedro, na pasta `milkyway-2d/originais-arte/lote-N/`, com o mesmo nome de arquivo; a coluna "Arquivo" traz o caminho pelo nome, sem link, como `Drive: milkyway-2d/originais-arte/lote-3/P-02_cavaleiro.png` ([ADR 0006](../docs/adr/0006-originais-de-arte-fora-do-git.md)).

**Uso pessoal, não comercial.** Em 2026-12-13 Pedro definiu o jogo como educativo e de uso pessoal ("Não eh comercial. Eh jogo educativo pra uso pessoal"). Por isso a conferência de uso comercial dos termos do Gemini deixou de ser pendência. Se um dia o jogo for vendido ou tiver fins comerciais, conferir os termos antes.

## Ferramentas usadas

| Ferramenta e modelo | Plano | Termos conferidos em | Uso comercial e propriedade do resultado |
| --- | --- | --- | --- |
| Gemini (banana3, como informado por Pedro), lote 1 | Não informado | Não conferidos (uso pessoal, não comercial) | Não se aplica enquanto o jogo for educativo e de uso pessoal; conferir antes de qualquer uso comercial |
| Gemini, lote 2 (modelo não informado; o lote 1 usou o banana3) | Não informado | Não conferidos (uso pessoal, não comercial) | Igual ao lote 1 |

## Peças

| ID | Arquivo | Ferramenta e modelo | Data | Semente | Pedido | Imagens de entrada | Limpeza feita | Aprovada por Pedro em |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| P-01 Operário | [P-01_operario.png](originais/lote-1/P-01_operario.png) | Gemini (banana3, como informado) | 2026-12-13 | Não informada | [personagens.md](prompts/personagens.md) P-01; a 2ª variação pediu mais chibi e o martelo fora do corpo | Não informadas | Nenhuma; não entra no jogo (referência de estilo das folhas de personagem) | 2026-12-13, 2ª variação |
| C-01 Grama 1 | [C-01_grama_1.png](originais/lote-1/C-01_grama_1.png) | Gemini (banana3, como informado) | 2026-12-13 | Não informada | [chao.md](prompts/chao.md) C-01 | Não informadas | Script: marca coberta com um pedaço da própria grama, luz igualada, emenda cruzada nas bordas, 1024 px, JPEG → `jogo/lote-1/grama_1.jpg`. Tufos em fileiras disfarçados no jogo pela mistura com a C-02 | 2026-12-13 |
| C-02 Grama 2 | [C-02_grama_2.jpg](originais/lote-1/C-02_grama_2.jpg) | Gemini (banana3, como informado) | 2026-12-13 | Não informada | [chao.md](prompts/chao.md) C-02 (adiantada do lote 2) | Não informadas | Script: luz igualada, emenda cruzada nas bordas, 512 px (o original é desse tamanho) → `jogo/lote-1/grama_2.jpg` | 2026-12-13 |
| C-05 Caminho | [C-05_caminho.png](originais/lote-1/C-05_caminho.png) | Gemini (banana3, como informado) | 2026-12-13 | Não informada | [chao.md](prompts/chao.md) C-05 | Não informadas | Script: marca coberta, luz igualada (corrige a borda de cima mais escura), emenda cruzada, 1024 px → `jogo/lote-1/caminho.jpg` | 2026-12-13 |
| N-01 Pinheiro 1 | [N-01_pinheiro_1.jpg](originais/lote-1/N-01_pinheiro_1.jpg) | Gemini (banana3, como informado) | 2026-12-13 | Não informada | [natureza.md](prompts/natureza.md) N-01 | Não informadas | Script: fundo e marca fora, contorno `#2a1b2e`, borda externa de 5 px, largura 230 px → `jogo/lote-1/pinheiro_1.png` | 2026-12-13, 3ª de três variações |
| N-04 Copa redonda 1 | [N-04_copa_redonda_1.png](originais/lote-1/N-04_copa_redonda_1.png) | Gemini (banana3, como informado) | 2026-12-13 | Não informada | [natureza.md](prompts/natureza.md) N-04 | Não informadas | Script: fundo, buracos de fundo entre os galhos e as duas marcas fora, contorno `#2a1b2e`, borda de 5 px, 280 px → `jogo/lote-1/copa_redonda_1.png`. As linhas internas ficaram legíveis no tamanho do jogo. No PR do lote 2, o contorno verde da copa também virou `#2a1b2e` | 2026-12-13 |
| N-07 Toco | [N-07_toco.png](originais/lote-1/N-07_toco.png) | Gemini (banana3, como informado) | 2026-12-13 | Não informada | [natureza.md](prompts/natureza.md) N-07 | Não informadas | Script: fundo cinza e marca fora, contorno `#2a1b2e`, borda de 5 px, 190 px → `jogo/lote-1/toco.png`. Lascas ficaram junto | 2026-12-13 |
| N-08 Rocha 1 | [N-08_rocha_1.png](originais/lote-1/N-08_rocha_1.png) | Gemini (banana3, como informado) | 2026-12-13 | Não informada | [natureza.md](prompts/natureza.md) N-08 | Não informadas | Script: fundo e marca fora, contorno `#2a1b2e`, borda de 5 px, 230 px → `jogo/lote-1/rocha_1.png`. Sombra oval no Godot | 2026-12-13 |
| N-09 Rocha 2 | [N-09_rocha_2.png](originais/lote-1/N-09_rocha_2.png) | Gemini (banana3, como informado) | 2026-12-13 | Não informada | [natureza.md](prompts/natureza.md) N-09 (adiantada do lote 2; saiu como monte de rochas) | Não informadas | Script: fundo e marca fora, contorno `#2a1b2e`, borda de 5 px, 270 px → `jogo/lote-1/rocha_2.png`. Até o lote 2 também fazia o veio vazio | 2026-12-13 |
| N-12 Ouro cheio | [N-12_ouro_cheio.png](originais/lote-1/N-12_ouro_cheio.png) | Gemini (banana3, como informado) | 2026-12-13 | Não informada | [natureza.md](prompts/natureza.md) N-12, ajustado no chat para seguir a pedra da N-09 | N-09 citada como referência de estilo; se a imagem foi anexada, não foi registrado | Script: marca fora (o fundo já era transparente), contorno escuro trocado por `#2a1b2e` (o marrom mais claro das pepitas ficou), borda de 6 px, 470 px → `jogo/lote-1/ouro_cheio.png`. Até o lote 2 também fazia o veio com pouco ouro | 2026-12-13, 2ª versão |
| E-01 Posto do Alvorecer | [E-01_posto_do_alvorecer.png](originais/lote-1/E-01_posto_do_alvorecer.png) | Gemini (banana3, como informado) | 2026-12-13 | Não informada | [construcoes.md](prompts/construcoes.md) E-01; mudanças da 2ª versão não registradas | Não informadas | Script: fundo e marca fora, contorno `#2a1b2e`, borda de 8 px, 768 px de largura para a base casar com 3 × 3 tiles → `jogo/lote-1/posto_do_alvorecer.png`. Sem bandeira | 2026-12-13, 2ª versão |
| N-13 Ouro com pouco | [N-13_ouro_com_pouco.png](originais/lote-2/N-13_ouro_com_pouco.png) | Gemini (modelo não informado) | 2026-12-13 | Não informada | [natureza.md](prompts/natureza.md) N-13 | N-12 Ouro cheio (2ª versão), como imagem a editar (indicada no pedido) | Script: fundo e marca fora, contorno `#2a1b2e`, borda de 6 px, na mesma escala da N-12 (487 px) → `jogo/lote-2/ouro_com_pouco.png`. Troca a N-12 no lugar quando o veio passa do limite de pouco ouro | 2026-12-13 |
| N-14 Ouro vazio | [N-14_ouro_vazio.png](originais/lote-2/N-14_ouro_vazio.png) | Gemini (modelo não informado) | 2026-12-13 | Não informada | [natureza.md](prompts/natureza.md) N-14; a 1ª tentativa ainda tinha ouro, e uma edição dela tirou todo o amarelo | N-12 Ouro cheio (2ª versão); depois, a 1ª tentativa da N-14 (indicada no pedido) | Script: igual à N-13 → `jogo/lote-2/ouro_vazio.png`. Troca a N-13 no lugar quando o ouro acaba | 2026-12-13, edição da 1ª tentativa |
| N-02 Pinheiro 2 | [N-02_pinheiro_2.png](originais/lote-2/N-02_pinheiro_2.png) | Gemini (modelo não informado) | 2026-12-13 | Não informada | [natureza.md](prompts/natureza.md) N-02 | N-01 Pinheiro 1 (indicada no pedido) | Script: fundo e marca fora, contorno marrom do tronco e das raízes trocado por `#2a1b2e`, borda de 5 px, na escala da N-01 (271 px) → `jogo/lote-2/pinheiro_2.png` | 2026-12-13 |
| N-03 Pinheiro 3 | [N-03_pinheiro_3.jpg](originais/lote-2/N-03_pinheiro_3.jpg) | Gemini (modelo não informado) | 2026-12-13 | Não informada | [natureza.md](prompts/natureza.md) N-03 | N-01 Pinheiro 1 (indicada no pedido) | Script: igual à N-02 (216 px) → `jogo/lote-2/pinheiro_3.png` | 2026-12-13 |
| N-05 Copa redonda 2 | [N-05_copa_redonda_2.png](originais/lote-2/N-05_copa_redonda_2.png) | Gemini (modelo não informado) | 2026-12-13 | Não informada | [natureza.md](prompts/natureza.md) N-05 | N-04 Copa redonda 1 (indicada no pedido) | Script: fundo e buracos fora, contorno verde da copa trocado por `#2a1b2e`, borda de 5 px, na escala da N-04 (217 px; ficou a árvore jovem) → `jogo/lote-2/copa_redonda_2.png` | 2026-12-13 |
| N-06 Copa redonda 3 | [N-06_copa_redonda_3.jpg](originais/lote-2/N-06_copa_redonda_3.jpg) | Gemini (modelo não informado) | 2026-12-13 | Não informada | [natureza.md](prompts/natureza.md) N-06 | N-04 Copa redonda 1 (indicada no pedido) | Script: igual à N-05 (323 px; ficou o carvalho grande) → `jogo/lote-2/copa_redonda_3.png` | 2026-12-13 |
| N-10 Rocha 3 | [N-10_rocha_3.png](originais/lote-2/N-10_rocha_3.png) | Gemini (modelo não informado) | 2026-12-13 | Não informada | [natureza.md](prompts/natureza.md) N-10 | N-09 Rocha 2 (indicada no pedido) | Script: fundo e marca fora, contorno `#2a1b2e`, borda de 5 px, na escala da N-09 (229 px) → `jogo/lote-2/rocha_3.png` | 2026-12-13 |
| N-11 Rocha baixa | [N-11_rocha_baixa.png](originais/lote-2/N-11_rocha_baixa.png) | Gemini (modelo não informado) | 2026-12-13 | Não informada | [natureza.md](prompts/natureza.md) N-11 | N-09 Rocha 2 (indicada no pedido) | Script: igual à N-10 (289 px) → `jogo/lote-2/rocha_baixa.png`. O topo claro não destoou no jogo | 2026-12-13 |
| C-09 Chão de floresta | [C-09_chao_de_floresta.png](originais/lote-2/C-09_chao_de_floresta.png) | Gemini (modelo não informado) | 2026-12-13 | Não informada | [chao.md](prompts/chao.md) C-09 | C-01 Grama 1 (indicada no pedido) | Script: estrela de canto apagada com a textura em volta, bordas suavizadas para emendar, 1024 px, JPEG → `jogo/lote-2/chao_de_floresta.jpg`. As faixas escuras não aparecem no jogo | 2026-12-13 |
| C-06 Grama escura | [C-06_grama_escura.png](originais/lote-2/C-06_grama_escura.png) | Gemini (modelo não informado) | 2026-12-13 | Não informada | [chao.md](prompts/chao.md) C-06 | C-01 Grama 1 (indicada no pedido) | Script: igual à C-09 → `jogo/lote-2/grama_escura.jpg`. No jogo fica só numa faixa em volta de floresta e rocha e, escurecida, sob as rochas, longe da C-09, então o padrão repetido não aparece | 2026-12-13 |
| C-07 Praça humana | [C-07_praca_humana.png](originais/lote-2/C-07_praca_humana.png) | Gemini (modelo não informado) | 2026-12-13 | Não informada | [chao.md](prompts/chao.md) C-07 | C-05 Caminho (indicada no pedido) | Script: igual à C-09 → `jogo/lote-2/praca_humana.jpg`. A cor ficou como veio: mais clara e quente que a base do posto, mas não destoou | 2026-12-13 |
| C-08 Praça lagarta | [C-08_praca_lagarta.png](originais/lote-2/C-08_praca_lagarta.png) | Gemini (modelo não informado) | 2026-12-13 | Não informada | [chao.md](prompts/chao.md) C-08 | C-05 Caminho (indicada no pedido) | Script: igual à C-09; a linha clara entre o alto e o pé sumiu com a suavização das bordas → `jogo/lote-2/praca_lagarta.jpg` | 2026-12-13 |
| C-03 Grama 3 | [C-03_grama_3.png](originais/lote-2/C-03_grama_3.png) | Gemini (modelo não informado) | 2026-12-13 | Não informada | [chao.md](prompts/chao.md) C-03; a 2ª tentativa, numa conversa nova, pediu o mesmo verde da C-01, tufos menores e nada repetido | C-01 Grama 1 (indicada no pedido) | Script: igual à C-09 → `jogo/lote-2/grama_3.jpg` | 2026-12-13, 2ª tentativa |
| C-04 Grama 4 | [C-04_grama_4.png](originais/lote-2/C-04_grama_4.png) | Gemini (modelo não informado) | 2026-12-13 | Não informada | [chao.md](prompts/chao.md) C-04 | C-01 Grama 1 (indicada no pedido) | Script: igual à C-09 → `jogo/lote-2/grama_4.jpg` | 2026-12-13 |
| N-15 Enfeites | [N-15_enfeites.png](originais/lote-2/N-15_enfeites.png) | Gemini (modelo não informado) | 2026-12-13 | Não informada | [natureza.md](prompts/natureza.md) N-15; a 2ª versão é uma edição da 1ª para contorno `#2a1b2e` grosso em todas as peças e bases retas | N-07 Toco; depois, a 1ª versão da N-15 (indicada no pedido) | Script: folha cortada em dez peças (três flores, tufo alto e baixo, cogumelos grandes e pequenos, dois grupos de pedrinhas e lascas), fundo e marca fora, borda de 3 px, 17% do tamanho da folha → `jogo/lote-2/flores_brancas.png` e outras nove | 2026-12-13, 2ª versão |

- **Pedido:** o ID do arquivo em `prompts/` e qualquer palavra trocada.
- **Imagens de entrada:** só arte do próprio projeto (folha aprovada, peça aprovada, render provisório), pelo ID ou caminho.
- **Limpeza feita:** fundo removido, contorno refeito, paleta reduzida, partes separadas, juntas pintadas, emenda corrigida, o que mais for.

## No jogo

Pontos do pé e tamanhos em `scripts/sprites.gd` (`Sprites.CATALOG`); como são desenhadas em [domains/arte-e-assets.md](../docs/domains/arte-e-assets.md). Ainda sem arte pintada: as sete unidades, o Forte dos lagartos, a Torre de vigia, o posto ferido e a bandeira do posto. As 15 peças do lote 2 estão no jogo: os três estados do ouro, mais variedade de árvores e rochas, enfeites espalhados e seis chãos novos.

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

## Pendências de limpeza do lote 2

Notas da revisão de cada peça no chat em 2026-12-13. Todas foram resolvidas pelo script; o que foi feito está na coluna "Limpeza feita" acima.

**Em todas as texturas de chão:** a estrela de canto da ferramenta aparece em quase todas e sai na limpeza. Quase todas repetem o mesmo bloco por dentro a cada metade da imagem (cerca de 1020 px em 2048), como a C-01; a C-04 e a C-07 não repetem. Testes de emenda em 3 × 3 foram feitos na revisão e não estão no repositório.

| ID | O que fazer |
| --- | --- |
| N-13 Ouro com pouco | Mesma silhueta da N-12. Conferir o contorno das pepitas, como na N-12. |
| N-14 Ouro vazio | Sem amarelo nenhum. Nada específico além do padrão. |
| N-02 Pinheiro 2 | Contorno do tronco e das raízes marrom: trocar por `#2a1b2e`. Mais largo que a N-01 (largura/altura 0,73 contra 0,61). |
| N-03 Pinheiro 3 | Contorno das raízes marrom, como a N-02. Só existe em JPEG de 832 × 1248. |
| N-05 Copa redonda 2 | Contorno verde em cerca de 2/3 da copa, como na N-04: trocar por `#2a1b2e`. O tronco ficou um pouco mais longo que "curto". |
| N-06 Copa redonda 3 | Contorno verde na copa, como a N-04 e a N-05. Margem lateral apertada, sem corte. Só existe em JPEG de 832 × 1248. |
| N-10 Rocha 3 | Mesma pedra da N-09. Base em dois lóbulos, assenta no chão. |
| N-11 Rocha baixa | Topo claro grande, por isso fica um pouco mais clara no conjunto. |
| C-09 Chão de floresta | Emenda boa; faixas escuras horizontais leves aparecem na repetição. |
| C-06 Grama escura | Mesmo desenho de manchas da C-09 (provável conversa do Gemini reaproveitada): alternar as duas no jogo pode mostrar o padrão. |
| C-07 Praça humana | Um pouco mais amarelada que a pedra clara da base do E-01: ajustar se destoar no jogo. |
| C-08 Praça lagarta | Mesmo desenho de manchas da C-05, mas mais escura e com palha. A emenda de cima com a de baixo deixa uma linha clara leve no 3 × 3: suavizar. |
| C-03 Grama 3 | Cor quase igual à C-01; tufos pequenos e espalhados. |
| C-04 Grama 4 | Sem repetição interna; os trevos são o que mais se nota quando ela se repete no mapa. |
| N-15 Enfeites | Folha com dez peças (três flores, dois tufos de grama, dois pares de cogumelos, dois grupos de pedrinhas, lascas): separar cada uma. Contorno já em ameixa escuro. |
