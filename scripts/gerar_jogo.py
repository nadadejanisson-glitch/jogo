import json
import os
import pathlib

ROOT = pathlib.Path(__file__).resolve().parents[1]
OUT = ROOT / "output"
OUT.mkdir(exist_ok=True)

# Gerador determinístico de protótipos: não usa API, chave ou serviço pago.
# A cada execução seleciona um conjunto diferente de plataformas e moedas.
variations = [
    {"name":"Vale Verde","platforms":[[0,400,800,50],[170,335,130,18],[360,275,130,18],[560,330,150,18]],"coins":[[220,300],[410,240],[620,295]],"sky":"#8ed6ff","ground":"#55a85b"},
    {"name":"Céu Azul","platforms":[[0,400,800,50],[110,340,120,18],[285,290,120,18],[465,235,120,18],[650,315,100,18]],"coins":[[160,305],[335,255],[515,200],[690,280]],"sky":"#9bdcff","ground":"#438f70"},
    {"name":"Ilha Dourada","platforms":[[0,400,800,50],[150,350,110,18],[315,300,110,18],[480,350,110,18],[630,285,120,18]],"coins":[[195,315],[360,265],[525,315],[675,250]],"sky":"#ffdca8","ground":"#4d9b68"},
    {"name":"Montanha","platforms":[[0,400,800,50],[90,340,120,18],[250,285,120,18],[420,230,120,18],[590,285,130,18]],"coins":[[135,305],[295,250],[465,195],[635,250]],"sky":"#b9c9ff","ground":"#628b61"},
]
run_number = int(os.environ.get("GITHUB_RUN_NUMBER", "1"))
level = variations[(run_number - 1) % len(variations)]
data = {
    "name": level["name"],
    "platforms": level["platforms"],
    "coins": level["coins"],
    "sky": level["sky"],
    "ground": level["ground"],
}
(OUT / "level-data.js").write_text(
    "/* Gerado automaticamente pelo simulador local da fábrica. */\n"
    "window.LEVEL_DATA = " + json.dumps(data, ensure_ascii=False) + ";\n",
    encoding="utf-8",
)
(OUT / "GERACAO.txt").write_text(
    f"Protótipo: {level['name']}\nExecução: {run_number}\n"
    "Método: gerador automático baseado em modelos; não é IA generativa.\n",
    encoding="utf-8",
)
print(f"Protótipo {level['name']} criado sem API externa.")
