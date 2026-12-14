# Estado atual

> Documento vivo. Atualize a cada PR que mude comportamento, estrutura ou dívidas.
> Última revisão: 2026-12-14, no PR da praça do posto no celular, sobre o commit `77c91b2`.

## Resumo

O jogo agora é um projeto Godot 4.8 exportado para a web ([ADR 0003](adr/0003-implementacao-godot.md)). A partida roda de ponta a ponta: humanos contra homens-lagarto num mapa de 96 × 96 tiles em labirinto de árvores, rochas e veios de ouro, com câmera de RTS, busca de caminho, colisão, HUD visível, minimapa, pausa, vitória, derrota e reinício. A cena é 2D isométrica 2:1 (`Node2D` com `Camera2D` e ordenação por Y, [ADR 0007](adr/0007-cena-2d-isometrica.md), etapa 1 da [ADR 0004](adr/0004-visual-2d-isometrico.md)). O cenário (chão, árvores, tocos, rochas, ouro nos três estados, enfeites) e o Posto do Alvorecer usam a arte pintada dos lotes 1 e 2; as sete unidades usam as folhas de personagem pintadas do lote 3 e a do Operário (`scripts/unit_look.gd`), com frente, costas e espelho. Forte, torre e efeitos continuam figuras 2D provisórias desenhadas por código (`scripts/figure.gd`) até chegar a arte deles. O código Phaser saiu do repositório (último commit com ele: `abcb70a`).

## O que funciona

| Área | Estado | Detalhe |
| --- | --- | --- |
| Partida | Funciona | Início, pausa, reinício, ondas por tempo, vitória e derrota. Ver [domains/partida-e-inimigo.md](domains/partida-e-inimigo.md) |
| Facções | Funciona | Humanos (jogador) e homens-lagarto (IA), com sete personagens. Ver [domains/faccoes-e-personagens.md](domains/faccoes-e-personagens.md) |
| Economia | Funciona | Operários coletam madeira e ouro e entregam no posto. Ver [domains/economia.md](domains/economia.md) |
| Unidades | Funciona | Mover, atacar, coletar, perseguir, ataque à distância. Ver [domains/unidades-e-combate.md](domains/unidades-e-combate.md) |
| Construções | Funciona | Posto, forte e torre de vigia posicionada pelo jogador. Ver [domains/construcoes.md](domains/construcoes.md) |
| Mapa e câmera | Funciona | Labirinto gerado, caminho por A*, câmera isométrica com pan, zoom, bordas e minimapa. Ver [domains/mapa-e-camera.md](domains/mapa-e-camera.md) |
| Controles | Funciona | Mouse, teclado e toque (toque, arrastar, pinça). Ver [domains/interface-e-controles.md](domains/interface-e-controles.md) |
| Arte | Em transição | Cenário e posto em sprites pintados dos lotes 1 e 2; unidades nas folhas pintadas do lote 3 e do Operário; forte e torre em figuras 2D provisórias com contorno `#2a1b2e`. Ver [domains/arte-e-assets.md](domains/arte-e-assets.md) |
| Build web | Funciona | `tools/build_web.sh` e CI em `.github/workflows/web.yml`. Ver [OPERATIONS.md](OPERATIONS.md) |
| Testes | Básico | `tests/smoke_test.gd`, 31 checagens (regras, mapa, enfeites, vista isométrica, ordenação por Y, estados do ouro, folhas das unidades com costas e espelho, e o chão dentro do limite de texturas do celular), roda sem tela |

## O que não existe

- Arte pintada para forte, torre, posto ferido e bandeira. Todas as peças dos lotes 1, 2 e 3 estão no jogo. A ferramenta foi o Gemini (Pedro escreveu "banana3" no lote 1), e o jogo é educativo e de uso pessoal, sem fins comerciais.
- Animação por quadros: as unidades balançam, se inclinam e avançam no golpe, mas a arma não sai separada para girar, como `assets/prompts/personagens.md` previa.
- Publicação: o workflow sabe publicar no GitHub Pages, mas só quando alguém roda à mão com "deploy" marcado. Nada foi publicado.
- Herói ou líder humano (o Chefe lagarto não tem par).
- IA lagarto com economia: os pescadores juntam madeira, mas o forte não gasta.
- Som, salvamento, menu inicial, tutorial além dos avisos, escolha de mapa ou semente.
- Progressão de RTS: tempo de treino e fila, população, obra pelo operário e reparo, níveis de base, melhorias, experiência, névoa de guerra e ponto de reunião. A ordem proposta está em [plans/progressao-rts.md](plans/progressao-rts.md).
- Leitor de tela: a interface do Godot não expõe o HUD a leitores de tela como o `index.html` fazia.

## Dívidas técnicas e inconsistências conhecidas

1. **Teste em aparelho real pendente.** O build web foi aberto num Chromium sem tela (WebGL por software), inclusive em modo celular com toque, mas não num celular de verdade nem com GPU real. Desempenho e legibilidade em tela pequena não foram medidos. O primeiro teste do Pedro num iPhone (2026-12-14) mostrou a praça do posto lilás: o shader do chão usava 11 texturas e o celular só dá 7 a um shader 2D do Godot. Corrigido juntando as texturas do chão numa só (`WorldMap.GROUND_LAYERS`); falta ver no iPhone de novo.
2. **Figuras provisórias.** Forte e torre são desenhos simples feitos por código, no mesmo contorno e paleta, só para jogar até chegar a arte pintada deles. Madeira e ouro carregados também são desenhados por código, nas costas das folhas pintadas.
3. **Balanceamento não testado.** Os números do Phaser foram portados; arqueiro, xamã e chefe são novos e não passaram por partidas reais.
4. **Build web grande.** Cerca de 32 MB (motor em WebAssembly). O primeiro carregamento no celular pode demorar.
5. **Acessibilidade.** Antes o HUD era só para leitor de tela; agora é só visual. Nenhum dos dois cobre os dois públicos.
6. **Recurso inimigo sem uso.** O estoque dos lagartos sobe e não serve para nada ainda.
7. **Originais de arte dos lotes 1 e 2 no repositório.** Somam cerca de 72 MB; não entram no build (`assets/originais/.gdignore`), mas todo clone baixa. Ficam como estão: do lote 3 em diante os originais vão para o Drive do Pedro e o repositório para de crescer ([ADR 0006](adr/0006-originais-de-arte-fora-do-git.md)). `tools/clean_art.py` pula com aviso a peça cujo original não está na máquina e aceita `--originais` e `--lote` (PR do lote 3).
8. **Desempenho da cena 2D não medido.** O mapa vira cerca de 5 mil `Sprite2D` em blocos de 16 × 16 tiles; o Godot descarta o que está fora da tela, mas a taxa de quadros no celular não foi medida (fica para a etapa 7 do plano). Se pesar, trocar os blocos por `MultiMeshInstance2D` ou `TileMapLayer`.
9. **`Entity` ainda mistura regra e visual.** A ADR 0004 previa separar a vista (`EntityView`) da regra; a ADR 0007 adiou isso. O desenho da unidade mora em `scripts/unit_look.gd`, mas `scripts/entity.gd` ainda cria sombra, anel e corpo.
10. **Espelhar textura com `draw_texture_rect` sai branco.** No renderizador de compatibilidade, retângulo com largura negativa ou transformação espelhada desenha uma caixa branca. Por isso enfeites e árvores são `Sprite2D` com `flip_h`; não voltar a desenhar sprite espelhado em `_draw`.
11. **Termos do Gemini não conferidos.** Não é pendência enquanto o jogo for educativo e de uso pessoal (decisão do Pedro em 2026-12-13). Vira pendência se o jogo passar a ter fins comerciais.
12. **Minimapa quadrado e vista em losango.** O minimapa continua com o norte para cima; a vista mostra o norte no alto à direita.
13. **Praça do posto e base do posto em tons diferentes.** A praça humana (C-07) é mais clara e quente que a pedra cinza-azulada da base do posto. Não destoou nas capturas; ajustar a cor no script se incomodar no jogo.
14. **Arma presa ao corpo dos personagens.** O golpe é o corpo inteiro se inclinando e avançando, porque a folha traz a arma pintada na mão. Separar a arma (ou pedir quadros de ataque) fica para quando houver animação de verdade. Na P-04 parte da linha de pesca sumiu na limpeza e a boia fica um pouco solta.

## Verificação feita nesta revisão

- PR do plano de progressão: só textos em `docs/`, sem código. O que o plano diz que existe foi conferido em `scripts/rules.gd` e `scripts/match.gd` (`buy` cria a unidade na hora, `place_tower` cria a torre pronta, nada de população, visão ou melhoria).
- PR do lote 3 no jogo: `tools/clean_art.py --originais /mnt/project-files/milkyway-2d/lote-3` gera as 14 vistas e deixa as peças dos lotes 1 e 2 idênticas byte a byte; sem `--originais`, pula as seis folhas com aviso. `godot --headless --import` sem erros, `--check-only` limpo e `SMOKE OK` (29/29). Quadros sem tela (Xvfb + OpenGL 3): combate na praça do posto, forte lagarto, pescadores com carga e vista de longe ([capturas](capturas/), `lote-3-*.jpg`). O export web roda no CI do PR. Celular real e partida inteira com mouse continuam sem teste.
- PR dos pedidos do lote 3: só textos em `assets/prompts/` e `docs/`, sem código. Conferido contra o código que a folha precisa de duas vistas com espelho (`Entity.face`), arma separada para o golpe e carga desenhada pelo jogo nas costas.
- PR da cena 2D: `godot --headless --import` sem erros, `--check-only` limpo em todos os scripts e `SMOKE OK` (28/28). Quadros renderizados sem tela (Xvfb + OpenGL 3): praça do posto, forte lagarto, torre atirando em lagartos e vista de longe ([capturas](capturas/), `cena-2d-*.jpg`). O export web roda no CI do PR (sem modelos de export nesta máquina). Celular real e partida inteira com mouse continuam sem teste.
- `godot --headless --import` sem erros de script; teste de fumaça `SMOKE OK` (26/26), no PR do lote 2.
- Quadros do lote 2 no jogo renderizados sem tela (Xvfb + OpenGL 3): praça do posto, forte lagarto, floresta mista e vista de longe ([capturas](capturas/)).
- Lote 1 regerado pelo script do lote 2: todas as peças idênticas byte a byte, menos a N-04, de propósito (contorno da copa).
- Revisão de docs (2026-12-13, sobre `fa0cf5d`): `godot --headless --import` sem erros de script e `SMOKE OK` (24/24) com o Godot 4.8 sem tela; com `docs/capturas/.gdignore`, o Godot não cria mais `.import` para as capturas.
- Quadros do lote 1 no jogo renderizados sem tela (Xvfb + OpenGL 3): posto, florestas, rochas, ouro, chão e o forte lagarto, em três zooms.
- Quadros renderizados sem tela (Xvfb + OpenGL 3) para conferir arte, mapa, seleção e HUD.
- Export web aberto em Chromium sem tela (WebGL 2): carrega sem erros de página; em modo celular (900 × 420, toque) o HUD aparece e um toque na carta da torre entra no modo de posicionamento.
- Workflow `Web build` no GitHub: verde no PR #8 e no push da `main` depois do merge (commit `ac13281`), com importação, teste de fumaça e export. A publicação foi pulada, como esperado.
- Não verificado: celular real, partida completa com mouse real.
