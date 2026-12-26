extends RefCounted
class_name LevelDesign

const RegionCatalog = preload("res://region_data.gd")
const VIEW_SIZE := Vector2i(1280, 720)
const FLOOR_Y := 680.0

# Cada Stage tem três Rooms jogáveis: entrada, travessia e arena.
# A geometria é procedural por região/área, mas mantém pontos de salto alcançáveis.
static func get_stage(region_id: int) -> Dictionary:
	var safe_id := clampi(region_id, 1, 11)
	var region := RegionCatalog.get_region(safe_id)
	var rooms: Array = []
	for area in range(1, 4):
		rooms.append(get_room_definition(safe_id, area))
	return {
		"stage_id": "stage_%02d" % safe_id,
		"region_id": safe_id,
		"name": str(region.get("name", "Região")),
		"boss": str(region.get("boss", "Chefe")),
		"viewport": VIEW_SIZE,
		"room_order": [rooms[0]["id"], rooms[1]["id"], rooms[2]["id"]],
		"rooms": rooms,
		"exits": RegionCatalog.get_routes(safe_id)
	}

static func get_room_definition(region_id: int, area_number: int) -> Dictionary:
	var region := clampi(region_id, 1, 11)
	var area := clampi(area_number, 1, 3)
	var room_type := ["entrada", "travessia", "arena"][area - 1]
	var room_name := ["Portão de Entrada", "Caminho das Ruínas", "Arena do Guardião"][area - 1]
	var platforms: Array = []
	var seed_value := region * 101 + area * 37
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	match area:
		1:
			platforms = [
				{"position":Vector2(300, 535),"size":Vector2(210, 26)},
				{"position":Vector2(620, 445),"size":Vector2(230, 26)},
				{"position":Vector2(960, 535),"size":Vector2(210, 26)}
			]
		2:
			platforms = [
				{"position":Vector2(220, 555),"size":Vector2(170, 26)},
				{"position":Vector2(470, 465),"size":Vector2(190, 26)},
				{"position":Vector2(740, 365),"size":Vector2(190, 26)},
				{"position":Vector2(1030, 475),"size":Vector2(190, 26)}
			]
		3:
			platforms = [
				{"position":Vector2(280, 545),"size":Vector2(180, 26)},
				{"position":Vector2(640, 505),"size":Vector2(250, 26)},
				{"position":Vector2(1000, 545),"size":Vector2(180, 26)}
			]
	# Varia altura e largura por região sem tornar os saltos impossíveis.
	for item in platforms:
		var shift := float((region * 13 + area * 7 + int(item.position.x)) % 3) * 12.0
		item.position.y -= shift
		if region % 2 == 0:
			item.position.x += 12.0 if item.position.x < 640.0 else -12.0
	return {
		"id":"r%d_%02d" % [region, area],
		"name":"%s — %s" % [room_name, RegionCatalog.get_region_name(region)],
		"type":room_type,
		"width":VIEW_SIZE.x,
		"height":VIEW_SIZE.y,
		"entry":Vector2(140, 610),
		"exit":Vector2(1190, 610),
		"spawn_left":Vector2(260, 570),
		"spawn_right":Vector2(1040, 570),
		"encounter":["horda_inicial","travessia_com_evento","miniboss"][area - 1],
		"platforms":platforms,
		"hazard_lanes":[Vector2(390, 624), Vector2(820, 624)],
		"secret_cache": area == 2 and region % 3 == 0
	}

static func get_room(stage: Dictionary, room_id: String) -> Dictionary:
	for room in stage.get("rooms", []):
		if str(room.get("id", "")) == room_id:
			return room.duplicate(true)
	return {}
