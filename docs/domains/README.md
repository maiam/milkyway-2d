# Domínios do jogo

Cada página descreve as regras de um domínio como estão no código hoje (Phaser, commit `abd1489`) e aponta onde elas vivem. O código é a fonte de verdade dos números; ao mudar uma regra, atualize a página no mesmo PR.

| Domínio | Página | Assuntos |
| --- | --- | --- |
| Economia | [economia.md](economia.md) | Madeira, ouro, custos, ciclo de coleta, estoques |
| Unidades e combate | [unidades-e-combate.md](unidades-e-combate.md) | Peão, guarda, saqueador, seleção, ordens, movimento, dano |
| Construções | [construcoes.md](construcoes.md) | Posto, forte, torre e posicionamento |
| Mapa e câmera | [mapa-e-camera.md](mapa-e-camera.md) | Terreno, rio, ponte, área caminhável, câmera em CSS, orientação |
| Interface e controles | [interface-e-controles.md](interface-e-controles.md) | Botões, HUD, dicas, atalhos, toque, tela cheia |
| Partida e inimigo | [partida-e-inimigo.md](partida-e-inimigo.md) | Início, ondas, pausa, vitória e derrota |
| Arte e assets | [arte-e-assets.md](arte-e-assets.md) | Inventário, origens, âncoras, animações |

Com a migração para Godot ([ADR 0002](../adr/0002-migracao-para-godot-e-mundo-grande.md)), estas páginas servem de especificação do comportamento a preservar ou a mudar de propósito. Quando a versão Godot assumir um domínio, a página passa a descrever a versão Godot e registra o que mudou.
