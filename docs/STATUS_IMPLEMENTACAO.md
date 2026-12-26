# Status de implementação — Guerreiro da Espada Azul

Atualizado em 25/12/2026.

## O que está integrado no branch `main`

- Projeto Godot 4.8, orientação horizontal, tela cheia e preset Android.
- Exportação Android configurada para API mínima 30 (Android 11), alvo 35 e arquitetura ARM64.
- Menu com seleção das classes Mago, Tank e Equilibrado, continuar, configurações e melhorias permanentes.
- Atributos-base das três classes preservados nos recursos de classe.
- Movimento, salto, dano, cura, controles de toque e HUD.
- Sistema de armas por classe com 12 armas originais, quatro raridades, atributos próprios e estilos de ataque corpo a corpo/projéteis.
- Arma equipada salva no progresso; inimigos comuns podem deixar uma arma de raridade superior.
- Habilidade ativa própria para cada classe, com recarga e controles por teclado/toque.
- Campanha com 11 regiões, rotas alternativas, três áreas por região, miniboss e chefe final.
- Geometria de plataformas própria para cada uma das 11 regiões, pronta para receber os cenários visuais finais.
- Escalonamento de vida, dano e velocidade dos inimigos conforme a progressão regional.
- Ataques especiais encadeados dos dois primeiros chefes: salto com ondas de impacto e preparação de dois segundos antes do enxame de esporos teleguiados.
- Hordas aleatórias preservadas: 12–18, 18–24 e 24–32 inimigos comuns por área, com ondas de 8–12.
- Inimigos comuns limitados a comportamentos e ataques básicos; padrões especiais exclusivos de minibosses e chefes.
- Padrões de ataque diferentes por região para minibosses e chefes; o chefe do Pântano usa projéteis lentos com perseguição suave.
- Armadilhas ambientais temáticas por região, com aviso antes da ativação.
- Chance de inimigos deixarem cura e ouro.
- Relíquias passivas, sinergias por família, limite de seis relíquias e melhorias permanentes.
- Loja de relíquias e opções de descanso/suprimentos nas salas de evento.
- Tela de derrota com reinício da tentativa; fragmentos de memória e melhorias permanentes permanecem.
- Recompensa da região final e encerramento narrativo de cada classe.
- Salvamento de progresso, ouro, relíquias, fragmentos e melhorias.

## Arquivos principais

- `godot/main.gd`: jogo, HUD, controles, eventos, loja, rotas, derrota e conclusão.
- `godot/campaign_director.gd`: sequência de áreas, hordas, armadilhas, minibosses e chefes.
- `godot/campaign_boss.gd`: padrões especiais por região.
- `godot/campaign_content.gd`: inimigos, histórias, recompensas e conteúdo de campanha.
- `godot/game_state.gd`: progresso e salvamento.
- `godot/run_relics.gd`: relíquias e sinergias.
- `godot/player.gd`, `godot/enemy.gd`, `godot/projectile.gd`, `godot/player_projectile.gd`: combate.
- `godot/weapon_system.gd`: catálogo, raridades e sorteio de armas.
- `godot/export_presets.cfg`: exportação Android.

## O que ainda depende de assets e validação externa

1. Importar os cenários, sprites, animações, efeitos e sons criados pelo usuário.
2. Trocar os polígonos temporários por cenas e animações finais.
3. Ajustar colisões e posições de plataformas depois de importar cada cenário.
4. Abrir o projeto no Godot 4.8.0 e corrigir qualquer erro que só apareça no runtime. A validação automática headless passou no GitHub Actions. O teste verifica as 11 regiões, rotas, chefes, minibosses, 33 grupos de inimigos, histórias das três classes, atributos-base, 12 armas, 22 relíquias e inicialização da cena principal. Isso ainda não substitui testes jogáveis prolongados e teste em aparelho.
5. Executar as 11 regiões do início ao fim, testando controles, colisões, drops, loja, eventos, salvamento, derrota e finais.
6. Exportar o APK Android e instalar em aparelho com Android 11 ou superior para validar desempenho, orientação, tela cheia e controles de toque.

## Limite de verificação

As alterações foram gravadas no GitHub. Não foi possível executar o projeto nem gerar/instalar o APK neste ambiente porque o executável do Godot não está disponível. Portanto, os itens acima são implementação no código e não uma declaração de teste concluído.
