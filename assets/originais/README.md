# Originais da arte gerada com IA

> Documento vivo. Regras na [ADR 0004](../../docs/adr/0004-visual-2d-isometrico.md#arte-gerada-com-ia); registro de cada peça em [../ORIGEM.md](../ORIGEM.md).

Esta pasta guarda as imagens **como saíram da ferramenta de IA e foram aprovadas por Pedro**, sem nenhuma limpeza. Elas são a fonte da limpeza, não arte do jogo.

- O arquivo `.gdignore` faz o Godot ignorar a pasta: nada aqui é importado nem entra no build web.
- Não edite estes arquivos. A versão limpa (fundo transparente, contorno `#2a1b2e`, paleta reduzida, tamanho final) é salva em outra pasta, que o jogo carrega, e ganha a coluna "Limpeza feita" no registro.
- Nome do arquivo: ID da peça em [prompts/](../prompts/README.md) e o nome curto, como `N-01_pinheiro_1.jpg`. O formato é o que a ferramenta entregou (PNG ou JPEG).
- Uma subpasta por lote de produção.
