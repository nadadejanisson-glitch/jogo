# Guerreiro da Espada Azul — Plano dos 11 cenários

## Direção geral

O jogo terá 11 regiões principais, com identidade visual e desafios próprios. A arte final (cenários, tilesets, personagens e efeitos) será criada separadamente; este documento serve como guia de conteúdo e integração para Godot.

A campanha terá caminhos ramificados. Em uma jornada, o jogador não precisa visitar as 11 regiões: as escolhas de rota podem levar a regiões diferentes. Regiões não visitadas permanecem disponíveis em outras jornadas, incentivando novas partidas.

## Estrutura de cada região

Cada região deve oferecer:
1. Entrada e trecho de exploração para apresentar o ambiente.
2. Duas ou três áreas de combate com combinações de inimigos comuns.
3. Um encontro opcional ou obrigatório com semi-chefe, com padrão especial próprio.
4. Uma arena de chefe com ataques e fases exclusivas.
5. Uma recompensa importante e uma escolha de rota para a próxima região.

Inimigos comuns usam ataques básicos: contato, golpes simples ou projéteis comuns. Habilidades especiais e padrões complexos ficam reservados aos semi-chefes e chefes.

## As 11 regiões

### 1. Floresta das Raízes
- Visual: floresta antiga, árvores enormes, raízes expostas, ruínas cobertas de musgo e luz verde atravessando a copa.
- Desafio: terreno irregular, plataformas naturais e inimigos da floresta.
- Chefe: Guardião da Raiz Antiga.
- Recompensas temáticas: Coração de Seiva Negra ou Garra de Raiz.
- Função: primeira região e apresentação das mecânicas de combate e escolha de rota.

### 2. Pântano dos Esporos
- Visual: água escura, árvores retorcidas, cogumelos gigantes, névoa baixa e fungos luminosos.
- Desafio: plataformas pequenas, áreas alagadas e inimigos que disparam projéteis simples.
- Chefe: Matriarca dos Esporos.
- Recompensas temáticas: Núcleo Micelial ou Manto do Brejo.

### 3. Minas da Ferrugem
- Visual: túneis profundos, trilhos quebrados, elevadores antigos, máquinas abandonadas e minério brilhante.
- Desafio: corredores estreitos, plataformas móveis e perigos ambientais claramente sinalizados.
- Chefe: Colosso de Sucata.
- Recompensas temáticas: Núcleo de Engrenagem ou Martelo de Minério.

### 4. Desfiladeiro dos Ventos
- Visual: penhascos, pontes suspensas, ruínas nas paredes rochosas e céu aberto.
- Desafio: saltos longos, plataformas móveis e correntes de vento que alteram os saltos.
- Chefe: Serpe do Vendaval.
- Recompensas temáticas: Pluma Tempestuosa ou Lança do Céu.

### 5. Ruínas da Maré
- Visual: templo antigo parcialmente submerso, salões de pedra, canais, estátuas e luz azul refletida na água.
- Desafio: alternância entre áreas secas e alagadas, mecanismos e passagens secretas.
- Chefe: Vigia das Profundezas.
- Recompensas temáticas: Pérola Abissal ou Tridente Partido.

### 6. Cidadela das Cinzas
- Visual: fortaleza queimada, muralhas rachadas, forjas apagadas, brasas e fumaça no horizonte.
- Desafio: plataformas sobre fornalhas, portas pesadas e inimigos resistentes.
- Chefe: Cavaleiro da Fornalha.
- Recompensas temáticas: Núcleo Incandescente ou Escudo de Cinzas.

### 7. Tundra do Eco
- Visual: montanhas congeladas, cavernas de gelo, pinheiros cobertos de neve e auroras distantes.
- Desafio: superfícies escorregadias, rajadas frias e caminhos verticais.
- Chefe: Titã do Gelo Silencioso.
- Recompensas temáticas: Coração Glacial ou Lâmina Invernal.

### 8. Jardim do Crepúsculo
- Visual: jardim antigo tomado por plantas gigantes, flores brilhantes, estátuas quebradas e céu violeta.
- Desafio: plataformas orgânicas, caminhos que se abrem e inimigos vegetais com ataques básicos.
- Chefe: Rainha do Jardim Velado.
- Recompensas temáticas: Semente do Crepúsculo ou Chicote de Espinhos.

### 9. Abismo de Cristal
- Visual: cavernas profundas com cristais luminosos, pontes translúcidas e grandes formações minerais.
- Desafio: plataformas frágeis, reflexos de luz e salas com múltiplos níveis.
- Chefe: Coração Prismático.
- Recompensas temáticas: Prisma Vivo ou Fragmento Ressonante.

### 10. Fortaleza do Eclipse
- Visual: castelo sombrio, torres altas, salões cerimoniais, vitrais partidos e céu coberto por eclipse.
- Desafio: combate mais exigente, armadilhas anunciadas e sequências de salas de elite.
- Chefe: Regente do Eclipse.
- Recompensas temáticas: Selo do Eclipse ou Manto Umbral.

### 11. Trono do Vazio
- Visual: dimensão final em ruínas, arquitetura suspensa, fragmentos de regiões anteriores e um horizonte cósmico.
- Desafio: mistura dos principais obstáculos aprendidos, encontros de elite e arena final em múltiplas etapas.
- Chefe final: Soberano do Vazio.
- Recompensa: conclusão da campanha e desbloqueios para novas jornadas.

## Mapa inicial de rotas

As rotas abaixo são uma proposta de estrutura para manter escolhas significativas e permitir campanhas diferentes:

- Região 1: escolher Região 2 ou Região 3.
- Região 2: escolher Região 4 ou Região 5.
- Região 3: escolher Região 5 ou Região 6.
- Região 4: escolher Região 7 ou Região 8.
- Região 5: escolher Região 8 ou Região 9.
- Região 6: escolher Região 9 ou Região 10.
- Regiões 7, 8 e 9: conduzem à Região 10.
- Região 10: conduz à Região 11.

A rota escolhida deve ser registrada no estado da partida e no salvamento. A região alternativa não escolhida pode ser visitada em outra jornada.

## Escopo de produção

Para cada região, produzir em etapas:
1. Guia visual e paleta de cores.
2. Tileset de chão, paredes, plataformas e elementos de fundo.
3. Parallax/fundo em camadas.
4. Elementos interativos e obstáculos.
5. Posições de entrada, pontos de combate, semi-chefe e chefe.
6. Integração das cenas no Godot e teste de colisões, câmera e desempenho Android.

## Regras de consistência

- Orientação horizontal e tela cheia.
- Pixel art legível em tela de celular.
- Silhuetas e projéteis devem contrastar com o cenário.
- O cenário não pode esconder ataques ou perigos.
- Cada região deve parecer visualmente diferente, mas manter a mesma linguagem artística.
- Evitar efeitos visuais excessivos que prejudiquem a leitura ou o desempenho no Android.
- Chefes e semi-chefes recebem padrões especiais; inimigos comuns ficam com ataques básicos.
