# Fontes de cenários e objetos ambientais — Guerreiro da Espada Azul

Este arquivo registra pacotes gratuitos pesquisados para ampliar os cenários provisórios do jogo. A seleção prioriza tilesets 2D em pixel art, fundos, plataformas, decoração e objetos de ambiente. **Não importar personagens, inimigos ou itens de combate desses pacotes**: os personagens principais e o conteúdo de combate permanecem separados.

## Pacotes aprovados para avaliação

| Pacote | Conteúdo ambiental | Licença indicada na fonte | Fonte |
|---|---|---|---|
| Multi Platformer Tileset — versão gratuita | 7 temas: floresta/campo, masmorra, deserto, neve, fortaleza, caverna e fábrica; tiles 16×16, fundos, props e elementos animados. A versão gratuita é limitada em relação à versão completa. | CC0, conforme catálogo; confirmar o arquivo de licença incluído no ZIP | https://shackhal.itch.io/multi-platformer-tileset |
| Pixel Platformer — Kenney | Mais de 200 sprites, tilesheets, blocos, itens de cenário e elementos de HUD. Usar somente tiles e decoração ambiental. | CC0 1.0 Universal | https://kenney-assets.itch.io/pixel-platformer |
| Strange Underground Platformer | Tiles 16×16, autotiles, vegetação, placas, tochas, correntes, cercas, portas, alavancas, baús, fundos e plataformas. | CC0, conforme OpenGameArt | https://opengameart.org/content/strange-underground-platformer |
| Pixel Platformer Blocks — Kenney | Mais de 80 blocos e peças de plataforma em quatro cores. | CC0 1.0 Universal | https://kenney-assets.itch.io/pixel-platformer-blocks |
| Pixel Platformer Industrial Expansion — Kenney | Mais de 110 peças industriais: barris, caixas, estruturas e decoração de fábrica. | CC0 1.0 Universal | https://kenney-assets.itch.io/pixel-platformer-industrial-expansion |

## Plano de integração no Godot

1. Baixar os arquivos somente das páginas originais dos autores.
2. Manter cada pacote em uma pasta própria, sem misturar tilesets de paletas diferentes.
3. Guardar o arquivo de licença e a URL de origem junto de cada pacote.
4. Separar exclusivamente tiles ambientais, fundos, plataformas e props; descartar personagens e conteúdo de combate que venham misturados.
5. Criar TileSet/TileMapLayer para cada tema e configurar colisões nas peças sólidas.
6. Usar fundos em camadas com Parallax2D para profundidade, sem alterar a posição ou colisão do piso jogável.
7. Testar cada sala no editor e no Android antes de substituir o cenário provisório.

## Compatibilidade visual

Os pacotes usam grades e paletas diferentes (incluindo 16×16 e estilos próprios). Não combinar todos na mesma sala. Escolher um pacote-base por região e usar os demais apenas em regiões separadas ou como props isolados, após ajuste de escala e paleta.

## Estado real desta etapa

Pesquisa e seleção inicial concluídas. **Os pacotes ainda não foram baixados nem adicionados como arquivos binários ao repositório**, e nenhum TileSet foi criado a partir deles nesta etapa. Não considerar os cenários finais integrados até que os ZIPs sejam obtidos, os arquivos sejam inspecionados e o projeto seja testado.
