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


# Geometria funcional provisória por região. Os visuais finais serão substituídos pelos cenários.
const PLATFORM_LAYOUTS := {
	1: [{"position":Vector2(360,520),"size":Vector2(230,28)},{"position":Vector2(760,420),"size":Vector2(230,28)},{"position":Vector2(1080,310),"size":Vector2(190,28)}],
	2: [{"position":Vector2(270,550),"size":Vector2(220,28)},{"position":Vector2(570,455),"size":Vector2(230,28)},{"position":Vector2(900,390),"size":Vector2(220,28)},{"position":Vector2(1120,520),"size":Vector2(180,28)}],
	3: [{"position":Vector2(320,510),"size":Vector2(220,28)},{"position":Vector2(640,390),"size":Vector2(250,28)},{"position":Vector2(980,510),"size":Vector2(220,28)}],
	4: [{"position":Vector2(260,555),"size":Vector2(200,28)},{"position":Vector2(540,445),"size":Vector2(220,28)},{"position":Vector2(840,330),"size":Vector2(220,28)},{"position":Vector2(1110,455),"size":Vector2(180,28)}],
	5: [{"position":Vector2(300,510),"size":Vector2(220,28)},{"position":Vector2(630,430),"size":Vector2(240,28)},{"position":Vector2(850,300),"size":Vector2(200,28)},{"position":Vector2(1080,520),"size":Vector2(180,28)}],
	6: [{"position":Vector2(260,520),"size":Vector2(220,28)},{"position":Vector2(520,370),"size":Vector2(220,28)},{"position":Vector2(830,480),"size":Vector2(240,28)},{"position":Vector2(1080,310),"size":Vector2(190,28)}],
	7: [{"position":Vector2(300,535),"size":Vector2(220,28)},{"position":Vector2(620,420),"size":Vector2(230,28)},{"position":Vector2(950,310),"size":Vector2(220,28)}],
	8: [{"position":Vector2(260,485),"size":Vector2(220,28)},{"position":Vector2(560,560),"size":Vector2(200,28)},{"position":Vector2(870,425),"size":Vector2(230,28)},{"position":Vector2(1110,315),"size":Vector2(180,28)}],
	9: [{"position":Vector2(300,520),"size":Vector2(220,28)},{"position":Vector2(560,370),"size":Vector2(220,28)},{"position":Vector2(850,500),"size":Vector2(220,28)},{"position":Vector2(1100,350),"size":Vector2(180,28)}],
	10: [{"position":Vector2(260,555),"size":Vector2(210,28)},{"position":Vector2(510,430),"size":Vector2(220,28)},{"position":Vector2(810,315),"size":Vector2(220,28)},{"position":Vector2(1090,465),"size":Vector2(180,28)}],
	11: [{"position":Vector2(250,525),"size":Vector2(210,28)},{"position":Vector2(520,390),"size":Vector2(220,28)},{"position":Vector2(780,270),"size":Vector2(220,28)},{"position":Vector2(1060,400),"size":Vector2(180,28)}]
}

static func get_platform_layout(region_id: int) -> Array:
	return PLATFORM_LAYOUTS.get(region_id, PLATFORM_LAYOUTS[1]).duplicate(true)

static func get_region(region_id: int) -> Dictionary:
	return REGIONS.get(region_id, REGIONS[1]).duplicate(true)

static func get_region_name(region_id: int) -> String:
	return str(get_region(region_id).get("name", "Região desconhecida"))

static func get_routes(region_id: int) -> Array:
	return get_region(region_id).get("routes", []).duplicate()

static func get_reward_options(region_id: int) -> Array:
	return get_region(region_id).get("rewards", []).duplicate()
