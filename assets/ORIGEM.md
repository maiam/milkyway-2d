# Origem da arte

> Documento vivo. Regra na [ADR 0004](../docs/adr/0004-visual-2d-isometrico.md#regra-de-licença-das-ferramentas-de-ia). Pedidos em [prompts/](prompts/README.md). Originais em [originais/](originais/README.md).
> Última revisão: 2026-12-13, lote 1 aprovado; ferramenta informada.

Uma linha por peça. O lote 1 foi aprovado por Pedro em 2026-12-13 e os originais estão no repositório, mas **nenhuma peça foi limpa ainda e nenhuma entrou no jogo**. Uma peça só entra no jogo depois da limpeza, com a coluna "Limpeza feita" preenchida.

## Ferramentas usadas

| Ferramenta e modelo | Plano | Termos conferidos em | Uso comercial e propriedade do resultado |
| --- | --- | --- | --- |
| Gemini (banana3, como informado por Pedro), lote 1 | Não informado | Não conferidos | A confirmar nos termos do Google: uso comercial e propriedade do resultado, no plano usado |

## Peças

| ID | Arquivo | Ferramenta e modelo | Data | Semente | Pedido | Imagens de entrada | Limpeza feita | Aprovada por Pedro em |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| P-01 Operário | [P-01_operario.png](originais/lote-1/P-01_operario.png) | Gemini (banana3, como informado) | 2026-12-13 | Não informada | [personagens.md](prompts/personagens.md) P-01; a 2ª variação pediu mais chibi e o martelo fora do corpo | Não informadas | Nenhuma (original) | 2026-12-13, 2ª variação |
| C-01 Grama 1 | [C-01_grama_1.png](originais/lote-1/C-01_grama_1.png) | Gemini (banana3, como informado) | 2026-12-13 | Não informada | [chao.md](prompts/chao.md) C-01 | Não informadas | Nenhuma (original) | 2026-12-13 |
| C-02 Grama 2 | [C-02_grama_2.jpg](originais/lote-1/C-02_grama_2.jpg) | Gemini (banana3, como informado) | 2026-12-13 | Não informada | [chao.md](prompts/chao.md) C-02 (adiantada do lote 2) | Não informadas | Nenhuma (original) | 2026-12-13 |
| C-05 Caminho | [C-05_caminho.png](originais/lote-1/C-05_caminho.png) | Gemini (banana3, como informado) | 2026-12-13 | Não informada | [chao.md](prompts/chao.md) C-05 | Não informadas | Nenhuma (original) | 2026-12-13 |
| N-01 Pinheiro 1 | [N-01_pinheiro_1.jpg](originais/lote-1/N-01_pinheiro_1.jpg) | Gemini (banana3, como informado) | 2026-12-13 | Não informada | [natureza.md](prompts/natureza.md) N-01 | Não informadas | Nenhuma (original) | 2026-12-13, 3ª de três variações |
| N-04 Copa redonda 1 | [N-04_copa_redonda_1.png](originais/lote-1/N-04_copa_redonda_1.png) | Gemini (banana3, como informado) | 2026-12-13 | Não informada | [natureza.md](prompts/natureza.md) N-04 | Não informadas | Nenhuma (original) | 2026-12-13 |
| N-07 Toco | [N-07_toco.png](originais/lote-1/N-07_toco.png) | Gemini (banana3, como informado) | 2026-12-13 | Não informada | [natureza.md](prompts/natureza.md) N-07 | Não informadas | Nenhuma (original) | 2026-12-13 |
| N-08 Rocha 1 | [N-08_rocha_1.png](originais/lote-1/N-08_rocha_1.png) | Gemini (banana3, como informado) | 2026-12-13 | Não informada | [natureza.md](prompts/natureza.md) N-08 | Não informadas | Nenhuma (original) | 2026-12-13 |
| N-09 Rocha 2 | [N-09_rocha_2.png](originais/lote-1/N-09_rocha_2.png) | Gemini (banana3, como informado) | 2026-12-13 | Não informada | [natureza.md](prompts/natureza.md) N-09 (adiantada do lote 2; saiu como monte de rochas) | Não informadas | Nenhuma (original) | 2026-12-13 |
| N-12 Ouro cheio | [N-12_ouro_cheio.png](originais/lote-1/N-12_ouro_cheio.png) | Gemini (banana3, como informado) | 2026-12-13 | Não informada | [natureza.md](prompts/natureza.md) N-12, ajustado no chat para seguir a pedra da N-09 | N-09 citada como referência de estilo; se a imagem foi anexada, não foi registrado | Nenhuma (original) | 2026-12-13, 2ª versão |
| E-01 Posto do Alvorecer | [E-01_posto_do_alvorecer.png](originais/lote-1/E-01_posto_do_alvorecer.png) | Gemini (banana3, como informado) | 2026-12-13 | Não informada | [construcoes.md](prompts/construcoes.md) E-01; mudanças da 2ª versão não registradas | Não informadas | Nenhuma (original) | 2026-12-13, 2ª versão |

- **Pedido:** o ID do arquivo em `prompts/` e qualquer palavra trocada.
- **Imagens de entrada:** só arte do próprio projeto (folha aprovada, peça aprovada, render provisório), pelo ID ou caminho.
- **Limpeza feita:** fundo removido, contorno refeito, paleta reduzida, partes separadas, juntas pintadas, emenda corrigida, o que mais for.

## Pendências de limpeza do lote 1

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
