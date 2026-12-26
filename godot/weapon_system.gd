extends RefCounted
class_name WeaponSystem

# Armas originais. Cada uma altera alcance, ritmo, dano e estilo do ataque.
const DATA := {
	"Foco Arcano": {"class":"Mago","rarity":"Comum","rank":0,"damage":0.90,"speed":1.0,"range":390.0,"projectile":true,"count":1,"spread":0.0,"description":"Projétil arcano direto."},
	"Cajado de Raios": {"class":"Mago","rarity":"Raro","rank":1,"damage":1.0,"speed":0.92,"range":440.0,"projectile":true,"count":2,"spread":0.12,"description":"Dois raios em leque."},
	"Orbe Prismático": {"class":"Mago","rarity":"Épico","rank":2,"damage":1.25,"speed":1.08,"range":480.0,"projectile":true,"count":1,"spread":0.0,"description":"Orbe pesado de alto impacto."},
	"Cetro do Eclipse": {"class":"Mago","rarity":"Lendário","rank":3,"damage":1.55,"speed":0.90,"range":520.0,"projectile":true,"count":3,"spread":0.20,"description":"Rajada tripla de energia."},
	"Martelo de Pedra": {"class":"Tank","rarity":"Comum","rank":0,"damage":1.18,"speed":1.18,"range":92.0,"projectile":false,"count":1,"spread":0.0,"description":"Golpe pesado de curto alcance."},
	"Escudo-Baluarte": {"class":"Tank","rarity":"Raro","rank":1,"damage":0.95,"speed":0.92,"range":112.0,"projectile":false,"count":1,"spread":0.0,"description":"Golpe amplo e controlado."},
	"Machado Sísmico": {"class":"Tank","rarity":"Épico","rank":2,"damage":1.38,"speed":1.12,"range":142.0,"projectile":false,"count":1,"spread":0.0,"description":"Ataque de grande alcance frontal."},
	"Martelo do Colosso": {"class":"Tank","rarity":"Lendário","rank":3,"damage":1.72,"speed":1.05,"range":164.0,"projectile":false,"count":1,"spread":0.0,"description":"Impacto devastador em área."},
	"Lâmina Curta": {"class":"Equilibrado","rarity":"Comum","rank":0,"damage":1.0,"speed":0.92,"range":104.0,"projectile":false,"count":1,"spread":0.0,"description":"Corte rápido e equilibrado."},
	"Lâminas Gêmeas": {"class":"Equilibrado","rarity":"Raro","rank":1,"damage":0.82,"speed":0.66,"range":112.0,"projectile":false,"count":1,"spread":0.0,"description":"Sequência de cortes velozes."},
	"Lança do Horizonte": {"class":"Equilibrado","rarity":"Épico","rank":2,"damage":1.22,"speed":0.88,"range":178.0,"projectile":false,"count":1,"spread":0.0,"description":"Estocada longa e precisa."},
	"Espada Azul": {"class":"Equilibrado","rarity":"Lendário","rank":3,"damage":1.52,"speed":0.72,"range":152.0,"projectile":false,"count":1,"spread":0.0,"description":"Corte lendário de grande alcance."}
}

static func get_weapon(weapon_name: String) -> Dictionary:
	return DATA.get(weapon_name, {}).duplicate(true)

static func get_class_weapons(class_id: String) -> Array:
	var result: Array = []
	for weapon_name in DATA:
		if str(DATA[weapon_name].get("class", "")) == class_id:
			result.append(weapon_name)
	return result

static func roll_weapon(class_id: String, region_id: int = 1) -> String:
	var maximum_rank := 1 if region_id <= 2 else (2 if region_id <= 6 else 3)
	var candidates: Array = []
	var weights: Array[int] = []
	for weapon_name in get_class_weapons(class_id):
		var item: Dictionary = DATA[weapon_name]
		var rank := int(item.get("rank", 0))
		if rank > maximum_rank:
			continue
		candidates.append(weapon_name)
		weights.append([60, 25, 12, 3][rank])
	var total := 0
	for weight in weights:
		total += weight
	var roll := randi_range(1, total)
	for index in range(candidates.size()):
		roll -= weights[index]
		if roll <= 0:
			return str(candidates[index])
	return str(candidates[0]) if not candidates.is_empty() else ""

static func get_rank(weapon_name: String) -> int:
	return int(DATA.get(weapon_name, {}).get("rank", -1))

static func get_rarity(weapon_name: String) -> String:
	return str(DATA.get(weapon_name, {}).get("rarity", "Sem arma"))
