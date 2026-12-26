extends Node
signal encounter_changed(title: String)

const EnemyScript = preload("res://enemy.gd")
const BossScript = preload("res://campaign_boss.gd")
const Content = preload("res://campaign_content.gd")
const TrapScript = preload("res://campaign_trap.gd")
const LevelDesign = preload("res://level_design.gd")

var player: Node2D
var running := false
var area_index := 0
var area_label: Label
var active_traps: Array[Node2D] = []
var current_room: Dictionary = {}

# Hordas maiores e aleatórias: o total aumenta nas áreas e nas regiões seguintes.
const AREA_COUNTS := [
	Vector2i(12, 18),
	Vector2i(18, 24),
	Vector2i(24, 32)
]

func start(player_node: Node2D, ui_layer: CanvasLayer) -> void:
	player = player_node
	area_label = Label.new()
	area_label.position = Vector2(32, 274)
	area_label.add_theme_font_size_override("font_size", 20)
	area_label.add_theme_color_override("font_color", Color("#ffd58a"))
	ui_layer.add_child(area_label)
	if not running:
		running = true
		_run_region()

func stop() -> void:
	running = false
	_clear_enemy_projectiles()
	for node in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(node):
			continue
		if node.has_method("abort_encounter"):
			node.abort_encounter()
		else:
			node.queue_free()
	for trap in active_traps:
		if is_instance_valid(trap):
			trap.queue_free()
	active_traps.clear()

func _clear_enemy_projectiles() -> void:
	for projectile in get_tree().get_nodes_in_group("enemy_projectiles"):
		if is_instance_valid(projectile):
			projectile.queue_free()

func _run_region() -> void:
	var region: Dictionary = Content.get_region(GameState.current_region_id)
	for area in range(3):
		area_index = area + 1
		current_room = LevelDesign.get_room_definition(GameState.current_region_id, area_index)
		var main_room_owner := get_parent()
		if main_room_owner.has_method("activate_room"):
			main_room_owner.activate_room(area_index)
		var enemy_names: Array = Content.get_area_enemies(GameState.current_region_id, area_index)
		if enemy_names.is_empty():
			enemy_names = ["Inimigo da região"]
		_set_title("%s | SALA %d/3 — %s" % [Content.get_act_name(GameState.current_region_id), area_index, str(current_room.get("name", region.get("name", "Região")))])
		_spawn_area_traps(area_index)
		var limits: Vector2i = AREA_COUNTS[area]
		var region_bonus: int = int((GameState.current_region_id - 1) / 2)
		var total_count := randi_range(limits.x + region_bonus, limits.y + region_bonus)
		await _run_horde(enemy_names, total_count)
		if not running:
			return
		if area_index < 3:
			for trap in active_traps:
				if is_instance_valid(trap):
					trap.queue_free()
			active_traps.clear()
			_clear_enemy_projectiles()
			var main := get_parent()
			if main.has_method("show_area_event"):
				await main.show_area_event(area_index)
			if not running:
				return
		if area_index == 3:
			await _spawn_boss(str(region.get("miniboss", "Miniboss")), true)
			if not running:
				return

	_set_title("CHEFE FINAL — " + str(region.get("boss", "Chefe")))
	await _spawn_boss(str(region.get("boss", "Chefe")), false)
	if not running:
		return
	running = false
	var main := get_parent()
	if main.has_method("show_route_choice"):
		main.show_route_choice()

func _run_horde(enemy_names: Array, total_count: int) -> void:
	var spawned := 0
	var wave_number := 0
	while spawned < total_count and running:
		wave_number += 1
		var wave_size := mini(randi_range(8, 12), total_count - spawned)
		_set_title("ÁREA %d/3 — ONDA %d | %d INIMIGOS" % [area_index, wave_number, total_count - spawned])
		for i in range(wave_size):
			var enemy_name := str(enemy_names.pick_random())
			_spawn_common(enemy_name, i)
			spawned += 1
		await _wait_until_clear()
		if not running:
			return
		if spawned < total_count:
			await get_tree().create_timer(0.8).timeout

func _spawn_area_traps(area_number: int) -> void:
	# Remove os perigos da área anterior para não acumular armadilhas.
	for old_trap in active_traps:
		if is_instance_valid(old_trap):
			old_trap.queue_free()
	active_traps.clear()
	var regional_traps: Array = _traps_for_region(GameState.current_region_id)
	# Dois obstáculos ambientais por área, em pontos diferentes da arena.
	for i in range(2):
		var trap := TrapScript.new()
		trap.trap_kind = str(regional_traps.pick_random())
		trap.damage = 12 + GameState.current_region_id
		var lanes: Array = current_room.get("hazard_lanes", [Vector2(390, 624), Vector2(820, 624)])
		trap.position = lanes[i % lanes.size()] + Vector2(randf_range(-35.0, 35.0), 0)
		get_parent().add_child(trap)
		active_traps.append(trap)

func _traps_for_region(region_id: int) -> Array:
	match region_id:
		1: return ["Raizes", "Espinhos"]
		2: return ["Esporos", "Mare"]
		3: return ["Engrenagens", "Brasa"]
		4: return ["Rajada", "Rajada"]
		5: return ["Mare", "Esporos"]
		6: return ["Brasa", "Engrenagens"]
		7: return ["Gelo", "Rajada"]
		8: return ["Espinhos", "Raizes"]
		9: return ["Cristal", "Cristal"]
		10: return ["FendaUmbral", "Rajada"]
		11: return ["PulsoVazio", "FendaUmbral"]
		_: return ["Raizes", "Espinhos"]

func _spawn_common(enemy_name: String, index: int) -> void:
	var enemy := EnemyScript.new()
	enemy.enemy_kind = _kind_for_enemy_name(enemy_name)
	enemy.campaign_display_name = enemy_name
	enemy.campaign_region_id = GameState.current_region_id
	# Formação em colunas e fileiras para evitar sobreposição nas hordas.
	var column := index % 7
	var row := int(index / 7)
	var left_anchor: Vector2 = current_room.get("spawn_left", Vector2(260, 570))
	var right_anchor: Vector2 = current_room.get("spawn_right", Vector2(1040, 570))
	var span := right_anchor.x - left_anchor.x
	var height_offset := 35.0 if enemy.enemy_kind == "Voador" else 0.0
	enemy.position = Vector2(left_anchor.x + fmod(float(column) * 113.0 + float(row % 2) * 53.0, span), left_anchor.y - float(row) * 70.0 - height_offset)
	enemy.set_meta("campaign_enemy_name", enemy_name)
	get_parent().add_child(enemy)


func _kind_for_enemy_name(enemy_name: String) -> String:
	var normalized := enemy_name.to_lower().replace("á", "a").replace("ã", "a").replace("â", "a").replace("é", "e").replace("ê", "e").replace("í", "i").replace("ó", "o").replace("ô", "o").replace("õ", "o").replace("ú", "u").replace("ç", "c")
	if normalized.contains("arqueiro") or normalized.contains("atirador") or normalized.contains("olho errante") or normalized.contains("fragmento flutuante"):
		return "ArqueiroEspinhoSeco"
	if normalized.contains("cogumelo") or normalized.contains("fungo"):
		return "CogumeloEsporifero"
	if normalized.contains("flor") or normalized.contains("semente") or normalized.contains("fada crepuscular"):
		return "FlorCarnivora"
	if normalized.contains("vespa") or normalized.contains("mosquito") or normalized.contains("mariposa") or normalized.contains("corvo") or normalized.contains("morcego") or normalized.contains("medusa") or normalized.contains("planador") or normalized.contains("gargula") or normalized.contains("harpia") or normalized.contains("agua-viva") or normalized.contains("espirito") or normalized.contains("espectro") or normalized.contains("fragmento flutuante"):
		return "Voador"
	if normalized.contains("saltador") or normalized.contains("lebre") or normalized.contains("lobo") or normalized.contains("cabra") or normalized.contains("enguia") or normalized.contains("sapo") or normalized.contains("rato") or normalized.contains("peixe-lamina") or normalized.contains("lagarto") or normalized.contains("assassino") or normalized.contains("inseto dimensional"):
		return "Rapido"
	if normalized.contains("guardiao de tronco"):
		return "GuardiaoTronco"
	if normalized.contains("golem") or normalized.contains("guardiao") or normalized.contains("sentinela") or normalized.contains("colosso") or normalized.contains("cavaleiro") or normalized.contains("construto") or normalized.contains("escaravelho") or normalized.contains("caranguejo") or normalized.contains("bisao") or normalized.contains("tita") or normalized.contains("urso") or normalized.contains("troll") or normalized.contains("concha") or normalized.contains("broca") or normalized.contains("perfurador") or normalized.contains("autômato") or normalized.contains("automato") or normalized.contains("soldado") or normalized.contains("guerreiro") or normalized.contains("guardiao coralino") or normalized.contains("trepadeira colossal"):
		return "Brutamontes"
	return "Normal"

func _spawn_boss(boss_name: String, mini: bool) -> void:
	_set_title(("MINIBOSS — " if mini else "CHEFE — ") + boss_name)
	var boss := BossScript.new()
	boss.boss_name = boss_name
	boss.is_miniboss = mini
	boss.region_id = GameState.current_region_id
	boss.max_health = (520 + GameState.current_region_id * 35) if mini else (1150 + GameState.current_region_id * 120)
	boss.contact_damage = 14 + GameState.current_region_id * 2 if mini else 24 + GameState.current_region_id * 3
	boss.position = Vector2(920, 570)
	get_parent().add_child(boss)
	await boss.defeated

func _wait_until_clear() -> void:
	while running:
		var remaining := 0
		for enemy in get_tree().get_nodes_in_group("enemies"):
			if is_instance_valid(enemy):
				remaining += 1
		if remaining == 0:
			return
		await get_tree().create_timer(0.35).timeout

func _set_title(value: String) -> void:
	encounter_changed.emit(value)
	if is_instance_valid(area_label):
		area_label.text = value
