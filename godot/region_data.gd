extends RefCounted
class_name RegionData

const REGIONS := {
	1: {"name": "Floresta das Raízes", "boss": "Guardião da Raiz Antiga", "rewards": ["Coração de Seiva Negra", "Garra de Raiz"], "routes": [2, 3]},
	2: {"name": "Pântano dos Esporos", "boss": "Matriarca dos Esporos", "rewards": ["Núcleo Micelial", "Manto do Brejo"], "routes": [4, 5]},
	3: {"name": "Minas da Ferrugem", "boss": "Colosso de Sucata", "rewards": ["Núcleo de Engrenagem", "Martelo de Minério"], "routes": [5, 6]},
	4: {"name": "Desfiladeiro dos Ventos", "boss": "Serpe do Vendaval", "rewards": ["Pluma Tempestuosa", "Lança do Céu"], "routes": [7, 8]},
	5: {"name": "Ruínas da Maré", "boss": "Vigia das Profundezas", "rewards": ["Pérola Abissal", "Tridente Partido"], "routes": [8, 9]},
	6: {"name": "Cidadela das Cinzas", "boss": "Cavaleiro da Fornalha", "rewards": ["Núcleo Incandescente", "Escudo de Cinzas"], "routes": [9, 10]},
	7: {"name": "Tundra do Eco", "boss": "Titã do Gelo Silencioso", "rewards": ["Coração Glacial", "Lâmina Invernal"], "routes": [10]},
	8: {"name": "Jardim do Crepúsculo", "boss": "Rainha do Jardim Velado", "rewards": ["Semente do Crepúsculo", "Chicote de Espinhos"], "routes": [10]},
	9: {"name": "Abismo de Cristal", "boss": "Coração Prismático", "rewards": ["Prisma Vivo", "Fragmento Ressonante"], "routes": [10]},
	10: {"name": "Fortaleza do Eclipse", "boss": "Regente do Eclipse", "rewards": ["Selo do Eclipse", "Manto Umbral"], "routes": [11]},
	11: {"name": "Trono do Vazio", "boss": "Soberano do Vazio", "rewards": ["Coroa do Vazio", "Fragmento do Vazio"], "routes": []}
}

static func get_region(region_id: int) -> Dictionary:
	return REGIONS.get(region_id, REGIONS[1]).duplicate(true)

static func get_region_name(region_id: int) -> String:
	return str(get_region(region_id).get("name", "Região desconhecida"))

static func get_routes(region_id: int) -> Array:
	return get_region(region_id).get("routes", []).duplicate()

static func get_reward_options(region_id: int) -> Array:
	return get_region(region_id).get("rewards", []).duplicate()
