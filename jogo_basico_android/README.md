# Aventura Azul — versão básica para Android

Jogo 2D simples em HTML, CSS e JavaScript. Feito para abrir no Chrome do Android, com botões grandes de toque, tela adaptável e modo instalável quando hospedado em HTTPS.

## Como testar
Abra `index.html` em um navegador. Para instalar como aplicativo, publique esta pasta em um site HTTPS e use **Adicionar à tela inicial** no Chrome.

## Controles
- ◀ / ▶: andar.
- PULAR: saltar.
- Colete moedas e alcance a bandeira.

## Sobre a build
Esta versão é web/PWA: não precisa compilar APK nem instalar ferramentas pesadas. Ela foi preparada para funcionar no navegador do celular. Ainda não é um APK Android.

## Arquivos
- `index.html`: tela e interface.
- `style.css`: visual responsivo e botões touchscreen.
- `game.js`: jogo e física básica.
- `manifest.webmanifest` e `sw.js`: suporte de instalação/cache PWA.
