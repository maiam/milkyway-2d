# ADR 0006: Originais de arte fora do Git a partir do lote 3

- **Status:** aceita (escolha do Pedro em 2026-12-13: "Fora do Git (Drive)")
- **Data:** 2026-12-13
- **Relação:** muda só onde ficam os originais da [ADR 0004](0004-visual-2d-isometrico.md#arte-gerada-com-ia). As regras de arte, limpeza e registro continuam as mesmas.

## Contexto

Os originais da arte gerada com IA ficam intactos em `assets/originais/lote-N/` e são a fonte de `tools/clean_art.py`. Não entram no build (`.gdignore`), mas todo clone baixa. Os lotes 1 e 2 somam cerca de 72 MB, para 26 das cerca de 51 peças planejadas. Seguindo assim, o repositório chegaria perto de 140 MB, e o peso fica no histórico para sempre.

As opções postas para o Pedro foram: continuar no Git, usar Git LFS (cota pequena de espaço e download no plano gratuito do GitHub, gasta a cada build) ou guardar os originais fora do repositório.

## Decisão

1. **Do lote 3 em diante, os originais ficam no Google Drive do Pedro**, na pasta `milkyway-2d/originais-arte`, com uma subpasta por lote (`lote-3`, `lote-4`…) e o mesmo nome de arquivo de hoje (`ID_nome-curto.ext`).
2. **Os lotes 1 e 2 ficam no repositório como estão.** Eles já estão no histórico; tirá-los agora quase não diminuiria o clone.
3. **O registro continua em `assets/ORIGEM.md`**, uma linha por peça. Para peças do Drive, a coluna "Arquivo" traz o caminho pelo nome (`Drive: milkyway-2d/originais-arte/lote-3/P-02_cavaleiro.png`), sem link, porque o repositório é público e a pasta é privada.
4. **Para limpar um lote do Drive**, baixa-se a subpasta dele para `assets/originais/lote-N/` na máquina de quem roda `tools/clean_art.py`. O `.gitignore` impede que esses arquivos entrem no Git. Só a versão limpa, em `assets/jogo/lote-N/`, vai para o repositório.

## Consequências

- O repositório para de crescer com originais; a arte do jogo continua toda no repositório, então o build e o CI não mudam.
- Regerar a arte de um lote do Drive exige baixar os originais dele antes. Hoje `tools/clean_art.py` processa todos os lotes de uma vez e falha se faltar um original: no PR do lote 3, o script precisa pular com aviso as peças cujo original não está na máquina, ou documentar que a pasta inteira deve ser baixada.
- O original depende de a pasta do Drive não ser apagada nem movida. Se for, a versão limpa no repositório continua valendo, mas não dá para refazer a limpeza.

## Alternativas consideradas

- **Continuar no Git.** Mais simples, mas o clone dobraria de tamanho e o peso fica no histórico.
- **Git LFS.** Mantém os originais junto do código, mas depende da cota do GitHub, e cada clone do CI gasta dela.
- **Tirar também os lotes 1 e 2 do repositório.** Exigiria reescrever o histórico para ter efeito; não compensa.
