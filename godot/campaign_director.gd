extends Node
signal encounter_changed(title: String)

const EnemyScript = preload("res://enemy.gd")
const BossScript = preload("res://campaign_boss.gd")
const Content = preload("res://campaign_content.gd")

var player: Node2D
var running := false
var area_index := 0
var area_label: Label

# Hordas maiores e aleatórias: o total aumenta nas áreas e nas regiões seguintes.
const AREA_COUNTS := [
	Vector2i(12, 18),
	Vector2i(18, 24),
	Vector2i(24, 32)
]

func start(player_node: Node2D, ui_layer: CanvasLayer) -> void:
	player = player_node
	area_label = Label.new()
	area_label.position = Vector2(32, 218)
	area_label.add_theme_font_size_override("font_size", 20)
	area_label.add_theme_color_override("font_color", Color("#ffd58a"))
	ui_layer.add_child(area_label)
	if not running:
		running = true
		_run_region()

func _run_region() -> void:
	var region: Dictionary = Content.get_region(GameState.current_region_id)
	var enemy_names: Array = region.get("common", [])
	if enemy_names.is_empty():
		enemy_names = ["Inimigo da região"]

	for area in range(3):
		area_index = area + 1
		_set_title("ÁREA %d/3 — %s" % [area_index, str(region.get("name", "Região"))])
		var limits: Vector2i = AREA_COUNTS[area]
		var region_bonus: int = int((GameState.current_region_id - 1) / 2)
		var total_count := randi_range(limits.x + region_bonus, limits.y + region_bonus)
		await _run_horde(enemy_names, total_count)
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
		var composition := _build_wave_composition(wave_size)
		for i in range(wave_size):
			var enemy_name := str(enemy_names.pick_random())
			_spawn_common(enemy_name, i, str(composition[i]))
			spawned += 1
		await _wait_until_clear()
		if not running:
			return
		if spawned < total_count:
			await get_tree().create_timer(0.8).timeout

func _build_wave_composition(wave_size: int) -> Array:
	# Cada onda mistura pressão corpo a corpo, um atirador e, às vezes, um voador.
	# São apenas arquétipos de ataque básico; não concedem habilidades especiais.
	var composition: Array = []
	composition.append("ArqueiroEspinhoSeco" if randf() < 0.5 else "CogumeloEsporifero")
	if wave_size >= 5 and randf() < 0.45:
		composition.append("Voador")
	if randf() < 0.35:
		composition.append("Brutamontes" if randf() < 0.5 else "Guardiao")
	var basic_kinds := ["Normal", "Rapido", "Saltador"]
	while composition.size() < wave_size:
		composition.append(basic_kinds.pick_random())
	composition.shuffle()
	return composition

func _spawn_common(enemy_name: String, index: int, kind: String) -> void:
	var enemy := EnemyScript.new()
	enemy.enemy_kind = _kind_for_enemy_name(enemy_name)
	enemy.campaign_display_name = enemy_name
	# Formação em colunas e fileiras para evitar sobreposição nas hordas.
	var column := index % 8
	var row := int(index / 8)
	var height_offset := 35.0 if enemy.enemy_kind == "Voador" else 0.0
	enemy.position = Vector2(260.0 + float(column) * 130.0, 570.0 - float(row) * 78.0 - height_offset)
	enemy.set_meta("campaign_enemy_name", enemy_name)
	get_parent().add_child(enemy)


func _kind_for_enemy_name(enemy_name: String) -> String:
	var normalized := enemy_name.to_lower()
	if normalized.contains("arqueiro"):
		return "ArqueiroEspinhoSeco"
	if normalized.contains("cogumelo"):
		return "CogumeloEsporifero"
	if normalized.contains("flor"):
		return "FlorCarnivora"
	if normalized.contains("vespa") or normalized.contains("mosquito") or normalized.contains("mariposa") or normalized.contains("corvo") or normalized.contains("morcego") or normalized.contains("medusa") or normalized.contains("planador") or normalized.contains("gargula"):
		return "Voador"
	if normalized.contains("saltador") or normalized.contains("lebre") or normalized.contains("lobo") or normalized.contains("cabra") or normalized.contains("enguia") or normalized.contains("sapo"):
		return "Rapido"
	if normalized.contains("guardiao de tronco"):
		return "GuardiaoTronco"
	if normalized.contains("golem") or normalized.contains("guardiao") or normalized.contains("sentinela") or normalized.contains("colosso") or normalized.contains("cavaleiro") or normalized.contains("construto") or normalized.contains("escaravelho de ferro") or normalized.contains("caranguejo") or normalized.contains("bisao") or normalized.contains("tita"):
		return "Brutamontes"
	return "Normal"

func _spawn_boss(boss_name: String, mini: bool) -> void:
	_set_title(("MINIBOSS — " if mini else "CHEFE — ") + boss_name)
	var boss := BossScript.new()
	boss.boss_name = boss_name
	boss.is_miniboss = mini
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
