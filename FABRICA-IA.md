# Fábrica automática de jogos

A fábrica cria protótipos e variações de fases sem precisar de chave de API, conta paga ou serviço externo.

## O que faz
- Alterna entre cenários com plataformas, moedas e cores diferentes.
- Atualiza os arquivos em `output/`.
- Salva cada geração na branch `fabrica-ia-jogos`.
- Pode ser executada manualmente ou diariamente às 23h de Brasília (02:00 UTC).

## Executar
No GitHub, abra **Actions → Fabrica Automatica de Jogos → Run workflow**.

## Importante
Esta versão é uma automação baseada em modelos e regras programadas. Ela não é uma IA generativa e não inventa código livremente. Não precisa de `OPENAI_API_KEY`.

O jogo é web (HTML/CSS/JavaScript), não APK. Abra `output/index.html` em um navegador ou hospede os arquivos para testar no celular.
