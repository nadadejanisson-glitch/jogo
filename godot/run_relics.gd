extends RefCounted
class_name RunRelics

# Relíquias originais: bônus passivos de sobrevivência e mobilidade.
# Não alteram os atributos-base das três classes.
const DATA := {
	"Coração de Seiva Negra": {"family":"Vitalidade","hp":18,"defense":0,"speed":0.0,"description":"Aumenta a vida máxima."},
	"Garra de Raiz": {"family":"Mobilidade","hp":0,"defense":1,"speed":0.04,"description":"Melhora ligeiramente a movimentação."},
	"Núcleo Micelial": {"family":"Vitalidade","hp":22,"defense":0,"speed":0.0,"description":"Aumenta a vida máxima."},
	"Manto do Brejo": {"family":"Proteção","hp":0,"defense":3,"speed":0.0,"description":"Aumenta a defesa."},
	"Núcleo de Engrenagem": {"family":"Mobilidade","hp":0,"defense":0,"speed":0.06,"description":"Melhora a movimentação."},
	"Martelo de Minério": {"family":"Proteção","hp":8,"defense":2,"speed":0.0,"description":"Concede vida e defesa."},
	"Pluma Tempestuosa": {"family":"Mobilidade","hp":0,"defense":0,"speed":0.08,"description":"Aumenta a velocidade."},
	"Lança do Céu": {"family":"Vitalidade","hp":12,"defense":1,"speed":0.0,"description":"Concede vida e defesa."},
	"Pérola Abissal": {"family":"Vitalidade","hp":24,"defense":0,"speed":0.0,"description":"Aumenta bastante a vida máxima."},
	"Tridente Partido": {"family":"Proteção","hp":0,"defense":4,"speed":0.0,"description":"Aumenta a defesa."},
	"Núcleo Incandescente": {"family":"Mobilidade","hp":0,"defense":1,"speed":0.05,"description":"Melhora a movimentação e a defesa."},
	"Escudo de Cinzas": {"family":"Proteção","hp":10,"defense":3,"speed":0.0,"description":"Concede vida e defesa."},
	"Coração Glacial": {"family":"Vitalidade","hp":28,"defense":0,"speed":0.0,"description":"Aumenta bastante a vida máxima."},
	"Lâmina Invernal": {"family":"Mobilidade","hp":0,"defense":2,"speed":0.04,"description":"Melhora a movimentação e a defesa."},
	"Semente do Crepúsculo": {"family":"Vitalidade","hp":16,"defense":1,"speed":0.0,"description":"Concede vida e defesa."},
	"Chicote de Espinhos": {"family":"Proteção","hp":0,"defense":4,"speed":0.0,"description":"Aumenta a defesa."},
	"Prisma Vivo": {"family":"Mobilidade","hp":8,"defense":0,"speed":0.07,"description":"Melhora a mobilidade e concede vida."},
	"Fragmento Ressonante": {"family":"Vitalidade","hp":20,"defense":1,"speed":0.0,"description":"Concede vida e defesa."},
	"Selo do Eclipse": {"family":"Proteção","hp":14,"defense":4,"speed":0.0,"description":"Concede vida e defesa."},
	"Manto Umbral": {"family":"Mobilidade","hp":0,"defense":2,"speed":0.09,"description":"Aumenta a velocidade e a defesa."},
	"Coroa do Vazio": {"family":"Vitalidade","hp":35,"defense":3,"speed":0.0,"description":"Relíquia final: grande bônus de vida e defesa."},
	"Fragmento do Vazio": {"family":"Proteção","hp":18,"defense":5,"speed":0.0,"description":"Relíquia final: grande bônus de defesa."}
}

static func get_bonus(relic_names: Array) -> Dictionary:
	var result := {"hp":0,"defense":0,"speed":0.0,"families":{}}
	var counts := {"Vitalidade":0,"Proteção":0,"Mobilidade":0}
	for item in relic_names:
		var data: Dictionary = DATA.get(str(item), {})
		if data.is_empty():
			continue
		result["hp"] += int(data.get("hp",0))
		result["defense"] += int(data.get("defense",0))
		result["speed"] += float(data.get("speed",0.0))
		var family := str(data.get("family",""))
		if counts.has(family):
			counts[family] += 1
	for family in counts:
		var amount: int = counts[family]
		if amount >= 2:
			match family:
				"Vitalidade": result["hp"] += 18
				"Proteção": result["defense"] += 2
				"Mobilidade": result["speed"] += 0.04
		if amount >= 4:
			match family:
				"Vitalidade": result["hp"] += 30
				"Proteção": result["defense"] += 4
				"Mobilidade": result["speed"] += 0.06
	result["families"] = counts
	return result

static func describe(item_name: String) -> String:
	return str(DATA.get(item_name, {}).get("description", "Relíquia desconhecida."))
