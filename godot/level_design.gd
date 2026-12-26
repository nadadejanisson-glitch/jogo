extends RefCounted
class_name LevelDesign

const RegionCatalog = preload("res://region_data.gd")

# Cada região é um Stage com três Rooms conectadas em sequência.
# Os encontros reais continuam sendo controlados pelo CampaignDirector.
const ROOM_TYPES := ["entrada", "travessia", "arena_final"]

static func get_stage(region_id: int) -> Dictionary:
	var safe_id := clampi(region_id, 1, 11)
	var region := RegionCatalog.get_region(safe_id)
	var base_width := 1280
	var rooms := [
		{"id":"r%d_01" % safe_id, "name":"Entrada", "type":"entrada", "width":base_width, "height":720, "encounter":"combate", "next":"r%d_02" % safe_id},
		{"id":"r%d_02" % safe_id, "name":"Travessia", "type":"travessia", "width":base_width, "height":720, "encounter":"evento_ou_combate", "next":"r%d_03" % safe_id},
		{"id":"r%d_03" % safe_id, "name":"Arena do Guardião", "type":"arena_final", "width":base_width, "height":720, "encounter":"miniboss_ou_chefe", "next":""}
	]
	return {
		"stage_id": "stage_%02d" % safe_id,
		"region_id": safe_id,
		"name": str(region.get("name", "Região")),
		"boss": str(region.get("boss", "Chefe")),
		"viewport": Vector2i(1280, 720),
		"room_order": ["r%d_01" % safe_id, "r%d_02" % safe_id, "r%d_03" % safe_id],
		"rooms": rooms,
		"exits": RegionCatalog.get_routes(safe_id),
		"platforms": RegionCatalog.get_platform_layout(safe_id)
	}

static func get_room(stage: Dictionary, room_id: String) -> Dictionary:
	for room in stage.get("rooms", []):
		if str(room.get("id", "")) == room_id:
			return room.duplicate(true)
	return {}
