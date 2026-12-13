# Domínios do jogo

Cada página descreve as regras de um domínio como estão no código (Godot, desde o PR #8, commit `ac13281`) e aponta onde elas vivem. O código é a fonte de verdade dos números (`scripts/rules.gd`); ao mudar uma regra, atualize a página no mesmo PR. Cada página tem uma seção "Mudanças em relação ao Phaser" para o que mudou de propósito na migração.

| Domínio | Página | Assuntos |
| --- | --- | --- |
| Facções e personagens | [faccoes-e-personagens.md](faccoes-e-personagens.md) | Humanos e homens-lagarto, papel de cada personagem, referências usadas |
| Economia | [economia.md](economia.md) | Madeira, ouro, custos, ciclo de coleta, estoques |
| Unidades e combate | [unidades-e-combate.md](unidades-e-combate.md) | Números de cada unidade, seleção, ordens, combate |
| Construções | [construcoes.md](construcoes.md) | Posto, forte, torre, veio de ouro e posicionamento |
| Mapa e câmera | [mapa-e-camera.md](mapa-e-camera.md) | Labirinto gerado, busca de caminho, colisão, câmera, minimapa |
| Interface e controles | [interface-e-controles.md](interface-e-controles.md) | HUD, mouse, teclado, toque, tela cheia |
| Partida e inimigo | [partida-e-inimigo.md](partida-e-inimigo.md) | Início, ondas, defesa do forte, pausa, vitória e derrota |
| Arte e assets | [arte-e-assets.md](arte-e-assets.md) | Direção de arte, inventário procedural, origem |
