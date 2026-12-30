extends Node2D

const PlayerScript = preload("res://survivor_player.gd")
const EnemyScript = preload("res://survivor_enemy.gd")
const ProjectileScript = preload("res://survivor_projectile.gd")
const GemScript = preload("res://survivor_gem.gd")

var player: CharacterBody2D
var elapsed := 0.0
var spawn_clock := 0.0
var attack_clock := 0.0
var enemy_count := 0
var xp := 0
var level := 1
var xp_goal := 5
var paused_for_level := false
var hud: CanvasLayer
var status_label: Label
var level_panel: PanelContainer
var health_label: Label
var game_over := false
var weapon_level := 1
var pickup_radius := 130.0

func _ready() -> void:
	_setup_input()
	_build_arena()
	_build_player()
	_build_hud()
	_build_touch_controls()
	_show_class_selection()

func _process(delta: float) -> void:
	if paused_for_level:
		return
	elapsed += delta
	spawn_clock += delta
	attack_clock += delta
	if spawn_clock >= maxf(0.45, 1.65 - elapsed * 0.008):
		spawn_clock = 0.0
		_spawn_enemy()
	if attack_clock >= player.attack_rate:
		attack_clock = 0.0
		_auto_attack()
	_update_hud()

func _build_arena() -> void:
	var floor := Polygon2D.new()
	floor.polygon = PackedVector2Array([Vector2(-3000,-3000),Vector2(3000,-3000),Vector2(3000,3000),Vector2(-3000,3000)])
	floor.color = Color("#182333")
	add_child(floor)
	for x in range(-2800, 2801, 160):
		var line := Line2D.new()
		line.points = PackedVector2Array([Vector2(x,-2800),Vector2(x,2800)])
		line.default_color = Color(0.18,0.28,0.37,0.25)
		line.width = 2
		add_child(line)
	for y in range(-2800, 2801, 160):
		var line := Line2D.new()
		line.points = PackedVector2Array([Vector2(-2800,y),Vector2(2800,y)])
		line.default_color = Color(0.18,0.28,0.37,0.25)
		line.width = 2
		add_child(line)

func _build_player() -> void:
	player = PlayerScript.new()
	player.position = Vector2.ZERO
	add_child(player)
	player.add_to_group("player")
	var camera := Camera2D.new()
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 5.0
	player.add_child(camera)
	camera.make_current()

func _build_hud() -> void:
	hud = CanvasLayer.new()
	add_child(hud)
	status_label = Label.new()
	status_label.position = Vector2(24,18)
	status_label.add_theme_font_size_override("font_size",22)
	status_label.add_theme_color_override("font_color",Color("#f3f6ff"))
	hud.add_child(status_label)
	health_label = Label.new()
	health_label.position = Vector2(24,52)
	health_label.add_theme_font_size_override("font_size",20)
	health_label.add_theme_color_override("font_color",Color("#ffb4b4"))
	hud.add_child(health_label)
	_update_hud()

func _build_touch_controls() -> void:
	var directions := [{"name":"move_left","text":"◀","pos":Vector2(36,570)},{"name":"move_right","text":"▶","pos":Vector2(148,570)},{"name":"move_up","text":"▲","pos":Vector2(92,510)},{"name":"move_down","text":"▼","pos":Vector2(92,630)}]
	for item in directions:
		var button := TouchScreenButton.new()
		button.action = item.name
		var shape := CircleShape2D.new()
		shape.radius = 35
		button.shape = shape
		button.position = item.pos
		button.visibility_mode = TouchScreenButton.VISIBILITY_TOUCHSCREEN_ONLY
		hud.add_child(button)
		var label := Label.new()
		label.text = item.text
		label.position = item.pos - Vector2(12,18)
		label.add_theme_font_size_override("font_size",25)
		label.add_theme_color_override("font_color",Color("#ffffff"))
		hud.add_child(label)

func _spawn_enemy() -> void:
	var enemy := EnemyScript.new()
	var angle := randf() * TAU
	var distance := randf_range(520.0, 760.0)
	enemy.position = player.global_position + Vector2.RIGHT.rotated(angle) * distance
	add_child(enemy)
	enemy_count += 1

func _auto_attack() -> void:
	var target: Node2D
	var best := 600.0
	for candidate in get_tree().get_nodes_in_group("survivor_enemies"):
		if not is_instance_valid(candidate):
			continue
		var d := player.global_position.distance_to(candidate.global_position)
		if d < best:
			best = d
			target = candidate
	if target == null:
		return
	var shot := ProjectileScript.new()
	shot.direction = (target.global_position - player.global_position).normalized()
	shot.damage = int((24 + level * 3 + weapon_level * 4) * player.damage_multiplier)
	shot.global_position = player.global_position
	if player.class_id == "Tank":
		shot.direction = Vector2.ZERO
		shot.speed = 0.0
		shot.damage = int(48 * player.damage_multiplier)
		shot.lifetime = 0.12
		shot.set_meta("area_radius", 125.0)
	add_child(shot)

func collect_xp(value: int) -> void:
	xp += value
	if xp >= xp_goal:
		xp -= xp_goal
		level += 1
		xp_goal = int(ceil(float(xp_goal) * 1.32)) + 1
		_show_level_choices()

func _show_level_choices() -> void:
	paused_for_level = true
	var panel := PanelContainer.new()
	panel.position = Vector2(420,210)
	panel.custom_minimum_size = Vector2(440,260)
	hud.add_child(panel)
	level_panel = panel
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation",14)
	panel.add_child(column)
	var title := Label.new()
	title.text = "NÍVEL %d — ESCOLHA UMA MELHORIA" % level
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var choices := [{"name":"Poder arcano","desc":"+25% de dano","kind":"damage"},{"name":"Passos velozes","desc":"+15% de velocidade","kind":"speed"},{"name":"Disparo rápido","desc":"Ataque automático mais frequente","kind":"rate"},{"name":"Vitalidade","desc":"+20 de vida máxima e cura","kind":"health"},{"name":"Arma aprimorada","desc":"+1 nível de arma e +4 de dano","kind":"weapon"},{"name":"Ímã de cristais","desc":"Atrai cristais de mais longe","kind":"magnet"}]
	choices.shuffle()
	for choice in choices:
		var button := Button.new()
		button.text = "%s — %s" % [choice.name, choice.desc]
		button.custom_minimum_size.y = 48
		button.pressed.connect(_choose_upgrade.bind(choice.kind))
		column.add_child(button)

func _choose_upgrade(kind: String) -> void:
	match kind:
		"damage": player.damage_multiplier *= 1.25
		"speed": player.move_speed *= 1.15
		"rate": player.attack_rate *= 0.85
		"health":
			player.max_health += 20
			player.health = mini(player.max_health,player.health+35)
		"weapon": weapon_level = mini(weapon_level+1,10)
		"magnet": pickup_radius += 80.0
	if is_instance_valid(level_panel):
		level_panel.queue_free()
	paused_for_level = false

func _update_hud() -> void:
	if is_instance_valid(status_label):
		status_label.text = "%s  |  %02d:%02d  |  NÍVEL %d  |  XP %d/%d  |  INIMIGOS %d" % [player.class_id.to_upper(),int(elapsed)/60,int(elapsed)%60,level,xp,xp_goal,get_tree().get_nodes_in_group("survivor_enemies").size()]
	if is_instance_valid(health_label):
		health_label.text = "VIDA %d / %d" % [player.health,player.max_health]

func _setup_input() -> void:
	for action in ["move_left","move_right","move_up","move_down"]:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
	var bindings := {"move_left":[KEY_A,KEY_LEFT],"move_right":[KEY_D,KEY_RIGHT],"move_up":[KEY_W,KEY_UP],"move_down":[KEY_S,KEY_DOWN]}
	for action in bindings:
		for keycode in bindings[action]:
			var event := InputEventKey.new()
			event.physical_keycode = keycode
			InputMap.action_add_event(action,event)

func _show_class_selection() -> void:
	paused_for_level = true
	var panel := PanelContainer.new()
	panel.position = Vector2(390,185)
	panel.custom_minimum_size = Vector2(500,350)
	hud.add_child(panel)
	level_panel = panel
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation",16)
	panel.add_child(column)
	var title := Label.new()
	title.text = "GUERREIRO DA ESPADA AZUL — ESCOLHA SUA CLASSE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var descriptions := {"Mago":"Vida menor · disparos arcanos à distância","Tank":"Muita vida · impacto em área","Equilibrado":"Mobilidade alta · combate versátil"}
	for selected_class_name in ["Mago","Tank","Equilibrado"]:
		var button := Button.new()
		button.text = selected_class_name + " — " + descriptions[selected_class_name]
		button.custom_minimum_size.y = 64
		button.pressed.connect(_select_class.bind(selected_class_name))
		column.add_child(button)

func _select_class(selected_class_name: String) -> void:
	GameState.selected_class = selected_class_name
	player.configure_class(selected_class_name)
	GameState.save_game()
	if is_instance_valid(level_panel):
		level_panel.queue_free()
	paused_for_level = false
