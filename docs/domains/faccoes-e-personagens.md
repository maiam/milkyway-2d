# Domínio: facções e personagens

> Fonte de verdade: `UNITS`, `FACTION_NAMES` e `START_UNITS` em `scripts/rules.gd`; aparência em `scripts/unit_look.gd` e `Sprites.CATALOG` (`scripts/sprites.gd`).
> Última revisão: 2026-12-14, no PR do lote 3 no jogo, sobre o commit `1228250`.

## Decisão de Pedro

Em 2026-12-13 Pedro pediu: "Vamos incluir os heróis no estilo. Use as imagens como referência para criar os personagens para o jogo. Nessa primeira fase quero humanos contra Homens lagartos (lizards)." Ele mandou sete imagens de referência: três humanos (cavaleiro, arqueiro, operário de obra) e quatro homens-lagarto (xamã, pescador, guerreiro, chefe).

As imagens servem só de referência de estilo e de classe. Elas **não** estão no repositório e não são usadas como asset: cada personagem tem uma folha pintada com IA a partir de descrições em palavras (P-01 a P-07, [assets/prompts/personagens.md](../../assets/prompts/personagens.md)), aprovada por Pedro e registrada em [assets/ORIGEM.md](../../assets/ORIGEM.md). No jogo desde o PR do lote 3 (`scripts/unit_look.gd`); antes eram figuras 2D desenhadas por código.

## Facções

| Facção | `side` | Base | Quem controla |
| --- | --- | --- | --- |
| Humanos | `humans` | Posto do Alvorecer (canto sudoeste) | Jogador |
| Homens-lagarto | `lizards` | Forte dos lagartos (canto nordeste) | IA |

## Personagens

| Personagem | `kind` | Facção | Papel | Referência usada | Equivalente na outra facção |
| --- | --- | --- | --- | --- | --- |
| Operário | `worker` | Humanos | Coletor (madeira e ouro) | Operário de obra: capacete com lanterna, colete laranja com faixas, marreta | Pescador lagarto |
| Cavaleiro | `knight` | Humanos | Combate corpo a corpo | Cavaleiro: armadura prateada, capa e pluma vermelhas, espada e escudo azul | Guerreiro lagarto |
| Arqueiro | `archer` | Humanos | Combate à distância | Arqueiro: gorro verde com pena, cachecol amarelo, aljava, arco | Xamã lagarto |
| Pescador lagarto | `lizard_fisher` | Homens-lagarto | Coletor (madeira) | Pescador: chapéu de palha, colete jeans, bandana, cesto de peixe, vara de bambu | Operário |
| Guerreiro lagarto | `lizard_warrior` | Homens-lagarto | Combate corpo a corpo; forma as ondas de ataque | Guerreiro: lança de pedra, escudo de pedra entalhado, colar de dentes, tanga de folhas | Cavaleiro |
| Xamã lagarto | `lizard_shaman` | Homens-lagarto | Combate à distância (magia); entra nas ondas a partir da 3ª | Xamã: máscara de madeira vermelha, coroa de penas, cabaça com fumaça mágica, cajado em espiral | Arqueiro |
| Chefe lagarto | `lizard_chief` | Homens-lagarto | Líder: guarda o forte, não sai nas ondas | Chefe: maior, capa, cinto de ossos, cocar com penas e caveira, cetro dourado com cabeça de lagarto | Nenhum por enquanto |

Números de cada personagem (vida, dano, alcance, velocidade, custo) estão em [unidades-e-combate.md](unidades-e-combate.md) e [economia.md](economia.md).

## Escolhas feitas na implementação

- **Mapeamento de papéis.** O Operário herda as regras do peão do Phaser e o Cavaleiro as do guarda. O Guerreiro lagarto herda as do saqueador. Arqueiro, Xamã e Chefe são unidades novas, criadas para dar uso às referências. O Xamã é o par à distância do Arqueiro.
- **Chefe sem par humano.** Pedro não mandou referência de um líder humano. O Chefe lagarto fica como líder defensivo do forte (alcance de perseguição limitado, `leash`) e o herói humano equivalente fica em [NEXT_STEPS.md](../NEXT_STEPS.md).
- **Pescador coleta madeira.** Os pescadores coletam madeira perto do forte e entregam no forte. O estoque dos lagartos ainda não é gasto (a IA não compra unidades); as ondas continuam por tempo, como no Phaser.
- **Leitura em vista de cima.** Cada personagem tem uma silhueta própria (chapéu, capacete, máscara, cocar) e uma cor de pele ou armadura distinta, porque de cima o chapéu e os ombros são o que mais aparece. O anel de seleção usa a cor da facção (azul para humanos, vermelho para lagartos).

## Onde mudar

- Novo personagem: entrada em `Rules.UNITS` (e em `Rules.COSTS`/`HOTKEYS` se o jogador puder comprar), folha pintada limpa por `tools/clean_art.py` (`CHARACTERS`), vistas `<kind>_front` e `<kind>_back` em `Sprites.CATALOG`, carta no HUD (`scripts/hud.gd`) e uma linha nesta página.
- Nome exibido: campo `name` em `Rules.UNITS`.
