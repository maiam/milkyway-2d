# Personagens

Pedido = estilo base ([README.md](README.md)) + enquadramento abaixo + assunto da peça + linha de referência. Negativo do README, acrescentando `multiple different characters, crowd, scenery, ground, cast shadow on background, floating, tiptoe, weapon touching the face, different outfits between views`.

As descrições vêm de [domains/faccoes-e-personagens.md](../../docs/domains/faccoes-e-personagens.md) e das cores das figuras provisórias (`scripts/figure.gd`). As imagens que Pedro mandou serviram só para essas descrições em palavras; não entram como imagem de entrada.

> Última revisão: 2026-12-14, no PR do lote 3 no jogo, sobre o commit `1228250`.

## Enquadramento

```text
Character turnaround sheet: exactly two full-body views of the same single character, side by side, same size, same scale, same outfit, both standing on the same invisible horizontal ground line. Left view: three-quarter front view, facing down and to the right toward the viewer. Right view: three-quarter back view, facing up and to the left away from the viewer. Both seen from slightly above, as in an isometric game. Chibi proportions: head about 40 percent of total height, short sturdy body, big hands and feet. Neutral idle standing pose, both feet flat on the ground and apart, arms held slightly away from the body. The weapon or tool is held in the right hand and the shield or second item in the left hand, both clearly apart from the body and never covering the face, so each part can be cut out. Plain pure white background, nothing else in the image.
```

## Peças

| ID | Peça | Lote | Ordem no lote | Referência para anexar |
| --- | --- | --- | --- | --- |
| P-01 | Operário | 1 | Feito (referência de estilo) | Nenhuma |
| P-03 | Arqueiro | 3 | 1ª | P-01 |
| P-02 | Cavaleiro | 3 | 2ª | P-01 |
| P-05 | Guerreiro lagarto | 3 | 3ª (define o corpo dos lagartos) | P-01 |
| P-04 | Pescador lagarto | 3 | 4ª | P-01 e P-05 aprovado |
| P-06 | Xamã lagarto | 3 | 5ª | P-01 e P-05 aprovado |
| P-07 | Chefe lagarto | 3 | 6ª | P-05 aprovado |

**Por que essa ordem.** Começa pelo humano mais parecido com o Operário (um item só, sem escudo nem capa), depois o Cavaleiro, que tem mais peças. Entre os lagartos, o Guerreiro vem primeiro: é a unidade que mais aparece nas ondas, e a folha dele fixa a pele, a cabeça e o rabo que os outros três repetem. O Chefe fica por último porque o tamanho dele (1,3 vez) é medido contra o Guerreiro aprovado.

**Linha de referência.** Vai no fim do pedido, antes do `Avoid:`, e muda conforme o que se anexa:

- Com a P-01: `Same art style, proportions, painting and two-view layout as the attached sheet, but a different character. Do not copy its outline color: the outline must be the thick uniform dark plum described above.`
- Com a P-01 e o Guerreiro lagarto: a frase acima, mais `Same lizardman species as the attached lizardman sheet: same head shape, eyes, scale texture, body size and tail, with this character's own colors and outfit.`
- Com o Guerreiro lagarto só (Chefe): `Same art style, lizardman species and two-view layout as the attached sheet. This character is about 1.3 times as tall and broad as the attached lizardman. Do not copy its outline color if it differs: the outline must be the thick uniform dark plum described above.`

A P-01 tem contorno marrom e veio antes das lições do lote 1; por isso a frase pede para não copiar a cor do contorno.

### P-01 Operário

```text
Subject: a cheerful stocky human construction worker. Yellow hard hat with a small headlamp, bright orange safety vest with lime-green reflective stripes over a brown plaid shirt, blue denim work pants, brown boots, big gloved hands holding a short heavy sledgehammer. Friendly round face with rosy cheeks and small tufts of brown hair. Human faction colors: blue accents with yellow and silver.
```

### P-03 Arqueiro

```text
Subject: a nimble human archer. Green hooded cap with a single long feather, bright yellow scarf, khaki tunic with a blue sash, brown leather belt and boots, quiver of arrows on the back. A wooden short bow held in the right hand, away from the body, string visible, no arrow on the string. Cheerful round face. Human faction colors: blue accents with yellow.
```

### P-02 Cavaleiro

```text
Subject: a sturdy human knight. Rounded silver plate armor with gold trim, short red cape, open-face silver helmet with a tall red plume, determined round face. Short broad sword in the right hand, round blue shield with a gold rim and a simple gold sun emblem in the left hand, both held out to the sides so they do not cover the body. Human faction colors: blue, yellow and silver.
```

### P-05 Guerreiro lagarto

```text
Subject: a fierce lizardman warrior. Teal-green scaly skin with a sand-colored belly, big yellow eyes, small sharp teeth, thick tail resting on the ground behind the feet and not touching the legs, slightly forward-leaning stance. Spear with a chipped gray stone blade in the right hand, round carved gray stone shield in the left hand, necklace of teeth, loincloth of big green leaves. Lizard faction colors: red and bone accents.
```

### P-04 Pescador lagarto

```text
Subject: a friendly lizardman fisher and gatherer. Bright lime-green scaly skin with a pale cream belly, big round yellow eyes, wide grin, thick tail resting on the ground behind the feet. Wide straw hat, faded denim vest, small red bandana around the neck, small woven fish basket hanging at the hip. Long bamboo fishing rod held upright in the right hand, away from the body. Lizard faction colors: green skin, red and bone accents.
```

### P-06 Xamã lagarto

```text
Subject: a mysterious lizardman shaman. Purple scaly skin with teal markings and a pale yellow belly, thick tail resting on the ground behind the feet. Carved red wooden mask covering the face, crown of colorful feathers. Tall wooden staff with a spiral top in the right hand, away from the body. A round gourd hanging from the belt with one small soft wisp of bright green smoke painted as a flat swirl. Lizard faction colors: red and bone accents.
```

### P-07 Chefe lagarto

```text
Subject: an imposing lizardman chief, clearly bigger and broader than a regular lizardman (about 1.3 times their size). Deep green scaly skin with a light green belly, thick tail resting on the ground behind the feet, proud expression. Feathered headdress with a small bone skull ornament, red cape, belt of bones. Golden scepter topped with a lizard head held in the right hand, away from the body. Lizard faction colors: red, bone and gold accents.
```

## O que mudou antes do lote 3

| Mudança | Por quê |
| --- | --- |
| Enquadramento: os dois pés no chão, as duas vistas na mesma linha de chão | Lição do lote 1 (rocha que parecia flutuar) e o ponto de apoio entre os pés |
| Arma na mão direita, escudo ou segundo item na esquerda, longe do rosto | Para um dia girar a arma em volta da mão no golpe, ela precisa sair inteira no recorte (por ora o jogo inclina o corpo todo) |
| Pescador com o cesto na cintura, não nas costas | O jogo desenha a carga de madeira nas costas de quem coleta |
| Xamã sem fumaça "brilhante" | O negativo proíbe `glow`; a fumaça vira um redemoinho pintado |
| Arqueiro com o arco na mão direita e faixa azul | Mesmo lado de arma de todas as folhas; cor da facção visível de longe |
| Cavaleiro com emblema simples no escudo | Sugestão desta revisão: dá ao escudo uma marca da facção; pode sair se Pedro preferir liso |
| Linha de referência e uma conversa por personagem | Lição do lote 2: conversa nova evita copiar detalhes; P-01 tem contorno marrom |

## Dicas

- **Uma conversa nova do Gemini por personagem**, com a referência da tabela anexada. Assim nenhuma folha copia detalhes da anterior.
- **Proporção 3:2** (termine com "Wide 3:2 image."). A P-01 veio em 2496 × 1664.
- Se a ferramenta trocar a roupa entre as duas vistas, gere de novo em vez de corrigir à mão: a folha é a base de tudo.
- Se o rabo, a arma ou o escudo encostar no corpo, peça de novo com "tail, weapon and shield clearly separated from the body".
- Se vier com fundo cinza ou contorno marrom, peça de novo na mesma conversa com "plain pure white background" e "thick dark plum outline"; a marca pequena de canto sai na limpeza.
- **Vistas e espelho no jogo.** A folha segue a P-01: frente olhando para baixo e à direita, costas olhando para cima e à esquerda, a arma na mão direita nas duas. O jogo vira o desenho para a esquerda ou para a direita conforme o movimento (`Entity.face` em `scripts/entity.gd`), e as vistas do jogo olham para a direita. Por isso a vista de costas é espelhada na limpeza (`tools/clean_art.py`) para olhar para cima e à direita, desde o PR do lote 3.
- **O que fica fora da folha, desenhado no jogo:** a carga (madeira e ouro) nas costas de quem coleta, o anel da facção, a sombra no chão e o golpe (por ora, o corpo inteiro se inclina e avança; a arma não sai separada).
- Herói humano (par do Chefe): sem pedido até Pedro decidir como ele é.
