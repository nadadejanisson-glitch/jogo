# Fábrica IA de Jogos

Esta pasta/branch é independente do jogo original. A carcaça reutilizável fica em `output/`:
- `index.html`
- `style.css`
- `game.js`

O workflow `.github/workflows/ia-fabrica.yml` está programado para tentar trabalhar diariamente às 23h no horário de Brasília (02:00 UTC), além de permitir execução manual.

## Ativação necessária
Para a IA gerar melhorias de verdade, configure no GitHub:
**Settings → Secrets and variables → Actions → New repository secret**
- Nome: `OPENAI_API_KEY`
- Valor: sua chave de API da OpenAI.

Não compartilhe essa chave no chat nem a coloque no código. O GitHub não fornece uma IA nem uma chave de API automaticamente. Sem esse secret, a rotina não chama a IA e mantém os arquivos iniciais.

Depois, abra **Actions → Fabrica IA de Jogos → Run workflow**. A cada execução bem-sucedida, os arquivos gerados são salvos em `output/` por um commit na branch `fabrica-ia-jogos`.

A IA está limitada a atualizar os três arquivos do protótipo web; ela não publica APK, não acessa outras ferramentas e não executa tarefas fora deste repositório.
