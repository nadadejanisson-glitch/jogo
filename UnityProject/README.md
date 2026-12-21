# Guerreiro da Espada Azul — Unity

Projeto Android 2D baseado em Unity 2022.3 LTS e C#.

## Estrutura
- Assets/Scripts/Player: movimento, pulo e ataque do jogador.
- Assets/Scripts/Combat: vida/dano dos inimigos.
- Assets/Scripts/Core: estado global e progressão.

## Abrir no Unity
Abra a pasta `UnityProject` no Unity Hub usando Unity 2022.3 LTS. Configure Android Build Support (SDK/NDK e OpenJDK) para gerar APK.

A cena, prefabs, UI touch e conteúdo visual ainda precisam ser montados/importados. Os scripts já expõem SetMoveInput(float), Jump() e Attack() para ligar aos botões de toque.

## Build automatizado
O workflow `.github/workflows/unity-android.yml` usa GameCI. É necessário cadastrar o arquivo de licença Unity no secret `UNITY_LICENSE` do repositório. Sem licença válida o runner não consegue abrir o Editor nem compilar.
