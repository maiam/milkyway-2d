# Operações

> Documento vivo. Atualize quando mudar a forma de rodar, verificar, gerar o build ou publicar.
> Última revisão: 2026-12-13, sobre a branch `godot-mapa-grande`.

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
tools/preview.sh 20 MW_FOCUS=84,14 MW_DISTANCE=14
```

Grava 20 quadros em `build/preview/`. Variáveis de ambiente opcionais, lidas por `Main._preview_from_env` só para isso: `MW_FOCUS=x,z` (ponto do mapa em tiles), `MW_DISTANCE` (zoom, de 8 a 38) e `MW_SELECT_ALL=1` (seleciona as unidades do jogador).

## CI e publicação

- `.github/workflows/web.yml` roda em todo PR e push na `main`: baixa o Godot 4.8 e os templates das releases do GitHub, roda `tools/build_web.sh` e guarda o build como artefato.
- Publicar no GitHub Pages: **Actions > Web build > Run workflow**, marcando "Publicar o build no GitHub Pages". Precisa do Pages ligado no repositório com origem "GitHub Actions". Nada é publicado sem essa ação manual.

## Histórico

- Até o commit `abcb70a` o jogo era o protótipo Phaser (`npm ci` e `npm start`). Para rodar aquela versão, faça checkout desse commit.
