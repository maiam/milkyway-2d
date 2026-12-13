# Estado atual

> Documento vivo. Atualize a cada PR que mude comportamento, estrutura ou dívidas.
> Última revisão: 2026-12-13, sobre o commit `9967d28` (pedidos de arte para IA) e o lote 1 de arte.

## Resumo

O jogo agora é um projeto Godot 4.8 exportado para a web ([ADR 0003](adr/0003-implementacao-godot.md)). A partida roda de ponta a ponta: humanos contra homens-lagarto num mapa de 96 × 96 tiles em labirinto de árvores, rochas e veios de ouro, com câmera de RTS, busca de caminho, colisão, HUD visível, minimapa, pausa, vitória, derrota e reinício. Toda a arte é 3D procedural no estilo cartoon pedido em [ADR 0002](adr/0002-migracao-para-godot-e-mundo-grande.md). O código Phaser saiu do repositório (último commit com ele: `abcb70a`).

## O que funciona

| Área | Estado | Detalhe |
| --- | --- | --- |
| Partida | Funciona | Início, pausa, reinício, ondas por tempo, vitória e derrota. Ver [domains/partida-e-inimigo.md](domains/partida-e-inimigo.md) |
| Facções | Funciona | Humanos (jogador) e homens-lagarto (IA), com sete personagens. Ver [domains/faccoes-e-personagens.md](domains/faccoes-e-personagens.md) |
| Economia | Funciona | Operários coletam madeira e ouro e entregam no posto. Ver [domains/economia.md](domains/economia.md) |
| Unidades | Funciona | Mover, atacar, coletar, perseguir, ataque à distância. Ver [domains/unidades-e-combate.md](domains/unidades-e-combate.md) |
| Construções | Funciona | Posto, forte e torre de vigia posicionada pelo jogador. Ver [domains/construcoes.md](domains/construcoes.md) |
| Mapa e câmera | Funciona | Labirinto gerado, caminho por A*, câmera com pan, zoom, bordas e minimapa. Ver [domains/mapa-e-camera.md](domains/mapa-e-camera.md) |
| Controles | Funciona | Mouse, teclado e toque (toque, arrastar, pinça). Ver [domains/interface-e-controles.md](domains/interface-e-controles.md) |
| Arte | Funciona | Modelos, materiais toon e contorno gerados por código. Ver [domains/arte-e-assets.md](domains/arte-e-assets.md) |
| Build web | Funciona | `tools/build_web.sh` e CI em `.github/workflows/web.yml`. Ver [OPERATIONS.md](OPERATIONS.md) |
| Testes | Básico | `tests/smoke_test.gd`, 21 checagens das regras, roda sem tela |

## O que não existe

- Arte final 2D no jogo: o lote 1 (11 peças) foi gerado com IA e aprovado por Pedro, e os originais estão em `assets/originais/lote-1/`, fora do build. Nenhuma peça foi limpa e nenhuma entrou no jogo; a ferramenta foi o Gemini (Pedro escreveu "banana3"), e os termos de uso comercial ainda não foram conferidos.
- Publicação: o workflow sabe publicar no GitHub Pages, mas só quando alguém roda à mão com "deploy" marcado. Nada foi publicado.
- Herói ou líder humano (o Chefe lagarto não tem par).
- IA lagarto com economia: os pescadores juntam madeira, mas o forte não gasta.
- Som, salvamento, menu inicial, tutorial além dos avisos, escolha de mapa ou semente.
- Leitor de tela: a interface do Godot não expõe o HUD a leitores de tela como o `index.html` fazia.

## Dívidas técnicas e inconsistências conhecidas

1. **Teste em aparelho real pendente.** O build web foi aberto num Chromium sem tela (WebGL por software), inclusive em modo celular com toque, mas não num celular de verdade nem com GPU real. Desempenho e legibilidade em tela pequena não foram medidos.
2. **Humanos leem mais como "chapéus" de cima.** Os lagartos ficaram bem legíveis; operário, cavaleiro e arqueiro dependem do zoom para distinguir o corpo.
3. **Balanceamento não testado.** Os números do Phaser foram portados; arqueiro, xamã e chefe são novos e não passaram por partidas reais.
4. **Build web grande.** Cerca de 32 MB (motor em WebAssembly). O primeiro carregamento no celular pode demorar.
5. **Acessibilidade.** Antes o HUD era só para leitor de tela; agora é só visual. Nenhum dos dois cobre os dois públicos.
6. **Recurso inimigo sem uso.** O estoque dos lagartos sobe e não serve para nada ainda.
7. **Originais de arte pesam no repositório.** Os 11 originais do lote 1 somam cerca de 33 MB. Não entram no build (`assets/originais/.gdignore`), mas todo clone baixa. Se os próximos lotes forem do mesmo tamanho, vale decidir entre Git LFS ou guardar os originais fora do repositório.
8. **Regra de arte desatualizada.** `CLAUDE.md` e `CONVENTIONS.md` ainda dizem "arte só gerada por código ou feita para o projeto", e a ADR 0004 ainda está como proposta no texto, embora o plano de arte com IA já esteja em uso.

## Verificação feita nesta revisão

- `godot --headless --import` sem erros de script; teste de fumaça `SMOKE OK` (21/21).
- Quadros renderizados sem tela (Xvfb + OpenGL 3) para conferir arte, mapa, seleção e HUD.
- Export web aberto em Chromium sem tela (WebGL 2): carrega sem erros de página; em modo celular (900 × 420, toque) o HUD aparece e um toque na carta da torre entra no modo de posicionamento.
- Workflow `Web build` no GitHub: verde no PR #8 e no push da `main` depois do merge (commit `ac13281`), com importação, teste de fumaça e export. A publicação foi pulada, como esperado.
- Não verificado: celular real, partida completa com mouse real.
