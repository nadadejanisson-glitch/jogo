# Reconstrução — Guerreiro da Espada Azul: Survivor Roguelite

## Direção de gameplay
A nova base adota o ciclo de sobrevivência de arena e evolução durante a partida popularizado por Vampire Survivors, mas mantém universo, personagens, armas, inimigos, regiões, nomes e arte originais. Não reutiliza código, sprites, áudio ou conteúdo protegido do jogo de referência.

## Loop principal
1. O personagem se movimenta livremente em arena top-down.
2. Armas atacam automaticamente os inimigos próximos.
3. Inimigos surgem em ondas progressivas e perseguem o jogador.
4. Derrotas geram cristais de experiência que podem ser coletados.
5. Ao subir de nível, o jogador escolhe uma melhoria.
6. A dificuldade escala com o tempo; a partida avança para elites, miniboss e chefe.

## Base técnica criada
- Cena inicial: `survivor_main.tscn`.
- Movimento top-down: `survivor_player.gd`.
- Inimigos perseguidores e dano de contato: `survivor_enemy.gd`.
- Projétil automático: `survivor_projectile.gd`.
- Cristais de experiência e atração: `survivor_gem.gd`.
- Arena, geração de inimigos, HUD, progressão e escolhas: `survivor_main.gd`.

## Próximos sistemas de produção
- Integrar as três classes (Mago, Tank e Equilibrado) com atributos e passivas distintas.
- Converter o catálogo de armas em armas automáticas com evoluções e sinergias.
- Criar experiência persistente, baús, relíquias e seleção de melhorias.
- Criar inimigos regionais, elites, minibosses e chefes com padrões próprios.
- Implementar mapas/regiões, ondas, eventos, chefes de fim de fase e meta-progressão.
- Criar controles touch completos, HUD de vida, pausa, derrota e salvamento.
- Substituir formas provisórias por sprites e cenários fornecidos para o projeto.
- Executar validação Godot, teste headless e build APK antes de entregar.

## Estado
Esta é a primeira fatia funcional da reconstrução, não o jogo completo nem um APK validado. A branch de trabalho é `rebuild-survivor`; a branch `main` anterior foi preservada.
