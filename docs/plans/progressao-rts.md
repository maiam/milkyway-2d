# Plano: progressão de RTS (o que falta produzir)

> Documento vivo. Proposta de ordem para mecânicas e lotes de arte, a partir de uma análise de convenções do gênero em Warcraft II/III e StarCraft I/II, feita a pedido do Pedro em 2026-12-14 ("Faz uma analisa na web dos tipos de construção, personagens, evolução do jogo, etc do warcraft E starcraft pra saber o que falta produzirmos").
> Última revisão: 2026-12-14, sobre o commit `dbcd979` (PR #24).
> Análise completa, com fontes: Claude Doc "O que falta no milkyway-2d: análise de RTS clássicos" (no Claude do Pedro).

Os clássicos servem só de referência de **convenções do gênero** (papéis, níveis, ritmo). Nomes, desenhos e história do milkyway-2d continuam originais, como manda a [ADR 0004](../adr/0004-visual-2d-isometrico.md) e o [CLAUDE.md](../../CLAUDE.md): nada de copiar personagens, prédios ou textos de outros jogos. Os nomes abaixo são sugestões e podem mudar.

## Lacunas principais

O jogo já tem o ciclo básico (coletar, comprar, lutar, derrubar a base inimiga), mas quase nada da camada de progressão:

1. **Treino com tempo e fila.** Hoje a unidade nasce na hora em que o jogador paga (`Match.buy`).
2. **Construção pelo operário.** A torre aparece pronta (`Match.place_tower`); não há obra nem reparo.
3. **População.** Nada limita o tamanho do exército.
4. **Níveis de base e pré-requisitos.** Posto e Forte não evoluem; nenhum prédio libera unidade.
5. **Melhorias.** Sem pesquisa de ataque, defesa ou coleta.
6. **Herói com níveis.** Sem herói humano; o Chefe lagarto não ganha experiência.
7. **Inimigo com economia.** Os lagartos coletam, mas atacam só por tempo (dívida 6 em [CURRENT_STATE.md](../CURRENT_STATE.md)).
8. **Névoa de guerra e visão.** O mapa inteiro fica visível.

## Mecânicas, em ordem

Cada item é um PR, com merge só no sim do Pedro. Números novos vão para `scripts/rules.gd`.

1. **Treino com tempo, fila e ponto de reunião.** Uma unidade por vez por prédio (5 a 12 s), fila de até 5, ponto de reunião no clique direito sobre o prédio.
2. **População.** Vagas por unidade (trabalhador 1, combate 2, elite 4); Casa de colonos e Ninho de ovos dão vagas; teto de 40 a 60; contador no HUD.
3. **Operário constrói.** O modo de posicionamento da torre vira genérico; obra com tempo e vida crescente; reparo gastando madeira.
4. **Inimigo com economia.** A IA lagarta gasta o estoque em guerreiros e xamãs, constrói ninhos e ataca pelo tamanho do exército; dificuldade opcional.
5. **Níveis de base e pré-requisitos.** Posto e Forte sobem dois níveis; requisitos declarados em `rules.gd`; carta bloqueada mostra o motivo.
6. **Melhorias.** Forja e Pedra de amolar com 3 a 4 pesquisas (ataque, armadura, coleta, vida dos prédios).
7. **Névoa de guerra.** Visão por unidade e prédio, áreas vistas em cinza, minimapa com a mesma névoa.
8. **Herói com níveis.** Herói humano e Chefe lagarto com experiência, 3 a 5 níveis, 2 habilidades e reviver na base.
9. **Unidades de nível 2 e 3.** Suporte, montaria, cerco e elite, uma de cada vez, com balanceamento depois de partidas reais.
10. **Som.** Efeitos curtos e música leve com licença aberta.

## Conteúdo proposto

### Construções

| Papel | Humanos | Homens-lagarto | Nível |
| --- | --- | --- | --- |
| Base | Posto do Alvorecer (existe) → Paço do Alvorecer → Bastião do Alvorecer | Forte dos lagartos (existe) → Forte de barro → Grande Toca | 1, 2, 3 |
| População | Casa de colonos | Ninho de ovos | 1 |
| Entrega de recursos | Armazém de madeira | Jangada-depósito | 1 |
| Infantaria | Caserna | Círculo de lanças | 1 |
| Melhorias | Forja | Pedra de amolar | 1 |
| Magia e suporte | Capela do sino | Cabana do xamã | 2 |
| Montarias | Estábulo | Viveiro de salamandras | 2 |
| Cerco | Oficina | Barraca do lança-pedras | 2 |
| Elite | Ateliê de engenhocas | Lagoa antiga | 3 |
| Defesa | Torre de vigia (existe) → Torre de balista | Paliçada de espinhos, Totem cuspidor | 1 e 2 |
| Herói | Salão do capitão | Altar do cocar | 1 |

### Unidades

| Papel | Humanos | Homens-lagarto | Nível |
| --- | --- | --- | --- |
| Trabalhador | Operário (existe) | Pescador lagarto (existe) | 1 |
| Corpo a corpo | Cavaleiro (existe) | Guerreiro lagarto (existe) | 1 |
| À distância | Arqueiro (existe) | Atirador de zarabatana | 1 |
| Suporte | Curandeira | Xamã lagarto (existe) | 2 |
| Montaria | Lanceiro montado | Cavaleiro de salamandra | 2 |
| Cerco | Balista sobre rodas | Lança-pedras de bambu | 2 |
| Elite | Guardião de bronze | Tartaruga de guerra | 3 |
| Herói | Capitã ou Capitão do Alvorecer | Chefe lagarto (existe) | 1 |

### Jeito de jogar de cada facção

- **Humanos constroem e reparam:** vários operários aceleram uma obra; reparo gasta madeira.
- **Lagartos se regeneram:** recuperam vida fora de combate, mais rápido perto da lagoa da base.
- **Lagartos chocam:** o Ninho guarda ovos que chocam com o tempo, e o jogador escolhe em que cada ovo vira.

## Lotes de arte, em ordem

Cada lote chega quando a mecânica que o usa existe ou está em andamento. Pedidos em [`assets/prompts/`](../../assets/prompts/README.md), originais no Drive pela [ADR 0006](../adr/0006-originais-de-arte-fora-do-git.md).

| Lote | Peças | Mecânica |
| --- | --- | --- |
| 4 (ampliado) | Forte e Torre pintados (E-04, E-07); obra em andamento 2 × 2 e 3 × 3; Casa de colonos; Ninho de ovos; Caserna; Círculo de lanças | Treino, população, construção |
| 5 (efeitos) | X-01 a X-05; fogo e fumaça de prédio ferido; ovo chocando | Combate e construção |
| 6 (interface) | I-01 a I-06; ícone de população; ícones de pesquisa; retratos das 7 unidades | População, fila, melhorias |
| 7 | Estados ferido e em ruínas (E-02, E-03, E-05, E-06, E-08, E-09); Armazém; Jangada-depósito; Forja; Pedra de amolar; Paliçada | Reparo, entrega, melhorias |
| 8 | Níveis 2 e 3 do Posto e do Forte; Capela do sino; Cabana do xamã | Níveis de base |
| 9 | Herói humano; Curandeira; Atirador de zarabatana; Lanceiro montado; Cavaleiro de salamandra | Herói e nível 2 |
| 10 | Balista; Lança-pedras; Guardião de bronze; Tartaruga de guerra; prédios de montaria, cerco e elite | Cerco e elite |

## Em aberto

- Animar as unidades por quadros (andar e golpe) antes de criar unidades novas, ou seguir com a folha inteira e o corpo se inclinando ([dívida 14](../CURRENT_STATE.md)).
- Teto de população e tempos de treino exatos: decidir depois de partidas reais.
- Os pedidos do lote 4 em [`assets/prompts/construcoes.md`](../../assets/prompts/construcoes.md) ainda cobrem só Posto, Forte e Torre; os prédios novos entram lá quando o lote 4 ampliado for pedido.
