# Operações

> Documento vivo. Atualize quando mudar a forma de rodar, verificar, gerar o build ou publicar.
> Última revisão: 2026-12-14, no PR do lote 3 no jogo, sobre o commit `1228250`.

## Requisitos

- [Godot 4.8-stable](https://github.com/godotengine/godot/releases/tag/4.8-stable), versão padrão (não a .NET).
- Templates de export do 4.8, para gerar o build web (no editor: **Editor > Gerenciar modelos de exportação**).
- Python 3, só para servir o build localmente.
- Opcional: `xvfb-run` e Mesa, para gravar quadros sem tela com `tools/preview.sh`.

Na linha de comando, os scripts usam o binário `godot` do PATH ou o que estiver em `GODOT=/caminho/do/godot`.

## Rodar no editor

Abra a pasta do repositório no Godot (Importar > `project.godot`) e pressione F5. A primeira abertura importa o ícone e gera a pasta `.godot/` (ignorada pelo Git).

## Testar as regras

```sh
godot --headless --import
godot --headless --script res://tests/smoke_test.gd
```

Termina com `SMOKE OK` e código 0, ou lista as checagens que falharam e sai com código 1.

## Gerar o build web

```sh
tools/build_web.sh
```

Importa, roda o teste de fumaça e exporta para `build/web/` (ignorada pelo Git). O preset "Web" é sem threads, então qualquer servidor estático serve, sem cabeçalhos COOP/COEP:

```sh
python3 -m http.server 8000 --directory build/web
```

Abra http://localhost:8000. Para testar no celular na mesma rede, use `--bind 0.0.0.0` e o IP do computador.

## Conferir a arte sem tela

```sh
tools/preview.sh 20 MW_FOCUS=84,14 MW_ZOOM=12
```

Grava 20 quadros em `build/preview/`. Variáveis de ambiente opcionais, lidas por `Main._preview_from_env` só para isso: `MW_FOCUS=x,y` (ponto do mapa em tiles), `MW_ZOOM` (altura visível em tiles, de 5,5 a 26; antes era `MW_DISTANCE`) `MW_SELECT_ALL=1` (seleciona as unidades do jogador) e `MW_DEMO=1` (dá recursos, treina cavaleiro e arqueiro, ergue uma torre e põe lagartos perto do posto, para capturas de combate).

## Limpar a arte gerada com IA

```bash
python3 tools/clean_art.py
python3 tools/clean_art.py --originais ~/Downloads/lote-3 --lote lote-3
```

Lê os originais em `assets/originais/lote-N/` (que não mudam; do lote 3 em diante eles ficam no Drive do Pedro, em `milkyway-2d/originais-arte/lote-N/`, e precisam ser baixados para essa pasta antes, sem entrar no Git, pela [ADR 0006](adr/0006-originais-de-arte-fora-do-git.md)) e grava a versão do jogo em `assets/jogo/lote-N/`, para todos os lotes de uma vez (ou só os de `--lote lote-N`, que pode repetir). Se um original não está na máquina, a peça é pulada com aviso e a versão já gerada em `assets/jogo/` fica como está. `--originais DIR` (pode repetir) diz outra pasta onde procurar, com ou sem a subpasta `lote-N/`. O que faz: fundo e marca-d'água fora, contorno `#2a1b2e` (inclusive o marrom ou verde da borda de árvores, listado em `EDGE`), recorte e tamanho final; a folha de enfeites (N-15) é cortada em peças; chão sem emenda e sem a estrela de canto; cada folha de personagem (P-01 a P-07, em `CHARACTERS`) é cortada na frente e nas costas, e as costas saem espelhadas, como `<nome>_frente.png` e `<nome>_costas.png`. Uma variação pode seguir a escala de outra peça (a largura vira o ID da peça de referência), para que todas as árvores ou rochas fiquem do mesmo tamanho. Imprime o ponto do pé de cada sprite, que vai em `Sprites.CATALOG` (`scripts/sprites.gd`). O resultado é sempre o mesmo para os mesmos originais. Precisa de Python 3 com Pillow, numpy e scipy. Depois de rodar, abra o Godot (ou `godot --headless --import`) para reimportar. Os `.import` dos sprites pedem mipmaps que preservam a cobertura do alfa e nada de compressão de vídeo; os do chão pedem WebP com perda (qualidade 0,82) e mipmaps. Ao criar um lote novo, o Godot gera os `.import` com o padrão: copie esses ajustes de um arquivo do lote 1 e reimporte.

## CI e publicação

- `.github/workflows/web.yml` roda em todo PR e push na `main`: baixa o Godot 4.8 e os templates das releases do GitHub, roda `tools/build_web.sh` e guarda o build como artefato.
- Publicar no GitHub Pages: **Actions > Web build > Run workflow**, marcando "Publicar o build no GitHub Pages". Precisa do Pages ligado no repositório com origem "GitHub Actions". Nada é publicado sem essa ação manual.

## Histórico

- Até o commit `abcb70a` o jogo era o protótipo Phaser (`npm ci` e `npm start`). Para rodar aquela versão, faça checkout desse commit.
