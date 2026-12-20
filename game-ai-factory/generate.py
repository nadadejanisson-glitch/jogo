#!/usr/bin/env python3
"""Gera uma carcaça simples de jogo usando a API de chat."""
import json
import os
import pathlib
import urllib.request

ROOT = pathlib.Path(__file__).resolve().parent
OUT = ROOT / "gerados"
ALLOWED = {"index.html", "style.css", "game.js", "README.md"}

def main():
    key = os.environ.get("OPENAI_API_KEY")
    if not key:
        raise SystemExit("Falta configurar o segredo OPENAI_API_KEY em Settings > Secrets and variables > Actions.")

    brief = (ROOT / "prompts" / "game-brief.md").read_text(encoding="utf-8")
    prompt = (
        brief
        + "\nResponda somente com um objeto JSON válido no formato "
        + '{"files":{"index.html":"...","style.css":"...","game.js":"...","README.md":"..."}}. '
        + "Crie código original, completo e funcional. Não use markdown fences."
    )
    payload = {
        "model": "gpt-4o-mini",
        "messages": [
            {"role": "system", "content": "Você é um desenvolvedor de jogos educativos. Produza código seguro, simples e original."},
            {"role": "user", "content": prompt}
        ],
        "temperature": 0.7,
        "response_format": {"type": "json_object"}
    }
    req = urllib.request.Request(
        "https://api.openai.com/v1/chat/completions",
        data=json.dumps(payload).encode("utf-8"),
        headers={"Authorization": "Bearer " + key, "Content-Type": "application/json"},
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=180) as response:
        result = json.loads(response.read().decode("utf-8"))
    content = result["choices"][0]["message"]["content"]
    generated = json.loads(content).get("files", {})
    if set(generated) != ALLOWED:
        raise SystemExit("A IA não retornou exatamente os quatro arquivos esperados.")
    OUT.mkdir(parents=True, exist_ok=True)
    for name, text in generated.items():
        if not isinstance(text, str) or len(text) > 150000:
            raise SystemExit("Conteúdo inválido ou grande demais: " + name)
        (OUT / name).write_text(text, encoding="utf-8")
    print("Protótipo gerado em", OUT)

if __name__ == "__main__":
    main()
