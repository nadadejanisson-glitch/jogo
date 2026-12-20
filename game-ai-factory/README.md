# Fábrica de Protótipos com IA

Este projeto cria uma estrutura inicial de jogo 2D reutilizável. A rotina agendada pede a uma IA que produza uma nova carcaça de jogo e salva os arquivos em `gerados/`.

## Como funciona
- Uma execução automática roda diariamente à meia-noite no horário de Brasília (03:00 UTC).
- A IA gera HTML, CSS, JavaScript e instruções.
- Os arquivos são salvos somente em `game-ai-factory/gerados/`; o jogo existente não é alterado.
- Também é possível iniciar manualmente pela aba **Actions**.

## Ativar a IA (necessário uma vez)
O GitHub não fornece um modelo de IA automaticamente. É necessário adicionar uma chave de API:
1. Abra **Settings → Secrets and variables → Actions** neste repositório.
2. Toque em **New repository secret**.
3. Nome: `OPENAI_API_KEY`.
4. Valor: sua chave de API da OpenAI.

Sem esse segredo, a rotina não consegue pedir geração ao modelo e encerra com uma mensagem explicativa. O uso da API pode gerar custos na conta do provedor.

## Onde encontrar os resultados
Veja os arquivos em `game-ai-factory/gerados/` após uma execução concluída.

## Segurança
A IA só pode criar os arquivos de saída permitidos. Ela não recebe acesso a segredos além da chave de API e não pode modificar o restante do repositório.
