import json
import os
import pathlib
import urllib.request

ROOT = pathlib.Path(__file__).resolve().parents[1]
OUT = ROOT / "output"
OUT.mkdir(exist_ok=True)

api_key = os.environ.get("OPENAI_API_KEY")
if not api_key:
    print("OPENAI_API_KEY não configurada. Mantendo a carcaça inicial; nenhuma chamada de IA foi feita.")
    raise SystemExit(0)

model = os.environ.get("OPENAI_MODEL", "gpt-4.1-mini")
prompt = """
Você é um assistente de desenvolvimento de jogos 2D para iniciantes.
Melhore o protótipo de plataforma que está em output/. Gere uma próxima versão
jogável, simples e compatível com navegador Android, usando apenas HTML, CSS
e JavaScript puro, sem bibliotecas externas, sem anúncios, sem coleta de dados,
sem rede e sem conteúdo impróprio. Controles de toque grandes, teclado opcional,
movimento, pulo, plataformas, moedas e objetivo de chegada.
Retorne SOMENTE um objeto JSON válido no formato:
{"files":{"index.html":"...","style.css":"...","game.js":"..."}}
Inclua o conteúdo completo dos três arquivos. Não crie outros caminhos.
Mantenha o código seguro, legível e com comentários em português.
"""

payload = {
    "model": model,
    "input": prompt,
    "text": {"format": {"type": "json_object"}}
}
req = urllib.request.Request(
    "https://api.openai.com/v1/responses",
    data=json.dumps(payload).encode(),
    headers={
        "Authorization": f"Bearer {api_key}",
        "Content-Type": "application/json"
    },
    method="POST"
)
with urllib.request.urlopen(req, timeout=90) as response:
    result = json.loads(response.read().decode())

text = ""
for item in result.get("output", []):
    for part in item.get("content", []):
        if part.get("type") in ("output_text", "text"):
            text += part.get("text", "")

if not text:
    raise RuntimeError("A IA não retornou conteúdo de texto.")

data = json.loads(text)
files = data.get("files", {})
required = {"index.html", "style.css", "game.js"}
if set(files) != required or not all(isinstance(files[k], str) and files[k].strip() for k in required):
    raise RuntimeError("Resposta inválida: eram esperados index.html, style.css e game.js.")

for name, content in files.items():
    (OUT / name).write_text(content, encoding="utf-8")

print("Protótipo atualizado pela IA:", ", ".join(sorted(files)))
