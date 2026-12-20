# Guerreiro da Espada Azul — Godot

Esta é a nova base Android nativa do projeto, em Godot 4. A pasta `godot/` fica separada do protótipo HTML que já existia no repositório.

## Estado atual

- Projeto Godot 4 com orientação horizontal.
- Primeira tela jogável de navegação e gestão de energia do grupo.
- Exportação Android configurada para APK de teste (arm64).
- A reconstrução das cenas, personagens, recursos e progressão do jogo original ainda está em andamento.

O APK Beta 0.4.0 foi empacotado com uma página HTML dentro de um invólucro Android. O conteúdo foi usado como referência para a reconstrução; não é uma conversão automática do HTML para Godot.

## Abrir no Godot

1. Instale o Godot 4.
2. Abra esta pasta como projeto existente.
3. Execute `Main.tscn`.

## Build Android

O workflow `.github/workflows/build-android.yml` exporta um APK de depuração e publica o arquivo como artefato da execução do GitHub Actions.

A chave privada que veio no ZIP não foi adicionada ao repositório. O build inicial é de depuração e usa assinatura de teste.
