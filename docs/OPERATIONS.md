# Operações

> Documento vivo. Atualize quando mudar a forma de rodar, verificar, gerar assets ou publicar.
> Última revisão: 2026-12-13.

## Requisitos

- Node.js (para instalar o Phaser via npm).
- Python 3 (para o servidor local).
- Pillow, só para regenerar a arte original (`pip install pillow`).

## Rodar localmente

```sh
npm ci
npm start
```

Abra http://localhost:3000. O `npm start` roda `python3 -m http.server 3000 --bind 0.0.0.0`, então o jogo também fica acessível pela rede local (útil para testar no celular).

O jogo depende de `node_modules/phaser/dist/phaser.min.js`. Sem `npm ci`, a página abre sem o jogo.

## Verificações antes de abrir um PR

Não há testes, lint nem CI. As verificações usadas até agora são:

```sh
node --check game.js
git diff --cached --check
```

E teste manual no navegador (Chromium), cobrindo pelo menos: seleção por clique, arraste e toque; coleta de madeira e ouro até a entrega; treinar peão e guarda; erguer torre; travessia da ponte; pausa e reinício; vitória e derrota; retrato, paisagem e tela cheia.

## Regenerar a arte original

```sh
python3 assets/draw.py
```

Atenção: o script sobrescreve PNGs que estão em uso (`keep`, `enemy`, `keep-damaged`, `enemy-damaged`, `tower`, `grass-0..3`, `raider-0..2`) e também gera 10 PNGs que o jogo não carrega mais. Não foi verificado se o resultado é idêntico aos arquivos atuais; confira o `git diff` antes de commitar. A arte vinda do Drive (`assets/lenhador/`, `assets/guerreiro/`, `assets/recursos/`) não é gerada pelo script.

## Publicação

Não existe build nem publicação. Para publicar a versão Phaser seria preciso enviar `index.html`, `style.css`, `game.js`, `assets/` e `node_modules/phaser/dist/phaser.min.js` mantendo os caminhos. A publicação prevista é o export Web da versão Godot ([ADR 0002](adr/0002-migracao-para-godot-e-mundo-grande.md)); o processo será descrito aqui quando existir.

## Variáveis de ambiente e segredos

Nenhum. O projeto não usa `.env`, chaves ou serviços externos.
