extends Node
signal encounter_changed(title: String)

const EnemyScript = preload("res://enemy.gd")
const BossScript = preload("res://campaign_boss.gd")
const Content = preload("res://campaign_content.gd")

var player: Node2D
var running := false
var area_index := 0
var area_label: Label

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
	for area in range(3):
		area_index = area + 1
		_set_title("ÁREA %d/3 — %s" % [area_index, str(region.get("name", "Região"))])
		var count := 3 + area
		for i in range(count):
			var enemy_name := str(enemy_names[(area * 3 + i) % enemy_names.size()])
			_spawn_common(enemy_name, i)
		await _wait_until_clear()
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

func _spawn_common(enemy_name: String, index: int) -> void:
	var enemy := EnemyScript.new()
	var kinds := ["Normal", "Rapido", "Brutamontes", "Voador", "Saltador", "Guardiao", "CogumeloEsporifero", "ArqueiroEspinhoSeco"]
	enemy.enemy_kind = kinds[(GameState.current_region_id + area_index + index) % kinds.size()]
	enemy.campaign_display_name = enemy_name
	enemy.position = Vector2(420 + float(index % 4) * 190.0, 570.0 - (35.0 if enemy.enemy_kind == "Voador" else 0.0))
	enemy.set_meta("campaign_enemy_name", enemy_name)
	get_parent().add_child(enemy)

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
			if is_instance_valid(enemy) and not enemy is BossScript:
				remaining += 1
		if remaining == 0:
			return
		await get_tree().create_timer(0.35).timeout

func _set_title(value: String) -> void:
	encounter_changed.emit(value)
	if is_instance_valid(area_label):
		area_label.text = value
