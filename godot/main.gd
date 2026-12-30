extends Node2D
signal area_event_finished

const PlayerScript = preload("res://player.gd")
const EnemyScript = preload("res://enemy.gd")
const CampaignDirectorScript = preload("res://campaign_director.gd")
const RegionCatalog = preload("res://region_data.gd")
const LevelDesign = preload("res://level_design.gd")
const ParallaxBackdropScript = preload("res://parallax_backdrop.gd")
const PreScenarioScript = preload("res://pre_scenario.gd")
const CollectiblePickupScript = preload("res://collectible_pickup.gd")
const BLUE_CRYSTAL_TEXTURE: Texture2D = preload("res://assets/collectibles/blue_crystal.png")
const GREEN_GEM_TEXTURE: Texture2D = preload("res://assets/collectibles/green_gem.png")
const CampaignContent = preload("res://campaign_content.gd")
const MAGE_DATA = preload("res://data/classes/mago.tres")
const TANK_DATA = preload("res://data/classes/tank.tres")
const BALANCED_DATA = preload("res://data/classes/equilibrado.tres")
const SKY := Color("#101d36")
const FLOOR_COLOR := Color("#394b3a")

var player: CharacterBody2D
var left_button: Button
var right_button: Button
var jump_button: Button
var attack_button: Button
var skill_button: Button
var region_label: Label
var story_label: Label
var health_label: Label
var relic_label: Label
var gold_label: Label
var weapon_label: Label
var route_panel: PanelContainer
var ui_layer: CanvasLayer
var campaign_director: Node
var game_over_shown: bool = false
var parallax_backdrop
var active_room_id: String = ""

func _ready() -> void:
	GameState.run_gold_changed.connect(_on_run_gold_changed)
	GameState.weapon_changed.connect(_on_weapon_changed)
	_setup_input()
	_build_world()
	_build_player()
	_build_touch_controls()
	_build_route_panel()
	campaign_director = CampaignDirectorScript.new()
	add_child(campaign_director)
	campaign_director.start(player, ui_layer)

func _activate_game_camera(camera: Camera2D) -> void:
	if is_instance_valid(camera):
		camera.make_current()
		camera.reset_smoothing()

func _setup_input() -> void:
	for action in ["move_left", "move_right", "jump", "attack", "skill"]:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
	_add_key("move_left", KEY_A)
	_add_key("move_left", KEY_LEFT)
	_add_key("move_right", KEY_D)
	_add_key("move_right", KEY_RIGHT)
	_add_key("jump", KEY_SPACE)
	_add_key("jump", KEY_W)
	_add_key("jump", KEY_UP)
	_add_key("attack", KEY_J)
	_add_key("attack", KEY_K)
	_add_key("skill", KEY_L)

func _add_key(action: String, key: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	InputMap.action_add_event(action, event)

func _get_selected_data() -> Resource:
	match GameState.selected_class:
		"Tank":
			return TANK_DATA
		"Equilibrado":
			return BALANCED_DATA
		_:
			return MAGE_DATA

func _build_world() -> void:
	# Fundo desenhado no mundo 2D, atrás do cenário. Evita que um
	# CanvasLayer de fundo cubra as montanhas, ruínas e o piso no Android.
	var background := Polygon2D.new()
	background.name = "WorldBackground"
	background.polygon = PackedVector2Array([
		Vector2(0, 0), Vector2(1280, 0),
		Vector2(1280, 720), Vector2(0, 720)
	])
	background.color = SKY
	background.z_index = -100
	background.z_as_relative = false
	add_child(background)

	var stage: Dictionary = LevelDesign.get_stage(GameState.current_region_id)
	parallax_backdrop = ParallaxBackdropScript.new()
	parallax_backdrop.name = "ParallaxBackdrop"
	parallax_backdrop.z_index = -30
	parallax_backdrop.z_as_relative = false
	add_child(parallax_backdrop)

	# Cenário provisório acima do fundo sólido e abaixo da geometria jogável.
	var pre_scenario := PreScenarioScript.new()
	pre_scenario.name = "PreScenario"
	pre_scenario.z_index = -10
	pre_scenario.z_as_relative = false
	add_child(pre_scenario)
	pre_scenario.configure(GameState.current_region_id)

	# Centraliza a câmera no mundo 1280x720. Sem Camera2D, a origem do mundo
	# fica no centro da tela e os objetos posicionados em 0..1280 podem sair da área visível.
	var game_camera := Camera2D.new()
	game_camera.name = "GameCamera"
	game_camera.position = Vector2(640, 360)
	game_camera.enabled = true
	game_camera.position_smoothing_enabled = false
	add_child(game_camera)
	# Ativa depois de entrar na árvore para evitar iniciar na origem (0, 0).
	call_deferred("_activate_game_camera", game_camera)

	_add_boundary_wall(Vector2(-12, 360), Vector2(48, 900), -1)
	_add_boundary_wall(Vector2(1292, 360), Vector2(48, 900), 1)
	activate_room(1)
	# Limites invisíveis impedem o personagem e os inimigos de saírem da arena.


	ui_layer = CanvasLayer.new()
	ui_layer.layer = 1
	add_child(ui_layer)

	var data := _get_selected_data()
	var title := Label.new()
	title.text = str(data.get("display_name")).to_upper() + " • PERSONAGEM"
	title.position = Vector2(32, 24)
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color("#e8f2ff"))
	ui_layer.add_child(title)

	region_label = Label.new()
	region_label.text = "REGIÃO %02d — %s" % [GameState.current_region_id, RegionCatalog.get_region_name(GameState.current_region_id)]
	region_label.position = Vector2(32, 184)
	region_label.add_theme_font_size_override("font_size", 21)
	region_label.add_theme_color_override("font_color", Color("#8ee3b2"))
	ui_layer.add_child(region_label)

	story_label = Label.new()
	story_label.text = CampaignContent.get_character_story(GameState.selected_class, GameState.current_region_id)
	story_label.position = Vector2(32, 218)
	story_label.size = Vector2(1080, 48)
	story_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story_label.add_theme_font_size_override("font_size", 14)
	story_label.add_theme_color_override("font_color", Color("#d7c7a8"))
	ui_layer.add_child(story_label)

	var stats := Label.new()
	stats.text = "Vida: %d   Dano: %d   Defesa: %d   Velocidade: %s   Ritmo de ataque: %s" % [
		int(data.get("max_health")),
		int(data.get("attack_power")),
		int(data.get("defense")),
		_speed_label(float(data.get("move_speed"))),
		_attack_label(float(data.get("attack_interval")))
	]
	stats.position = Vector2(34, 66)
	stats.add_theme_font_size_override("font_size", 17)
	stats.add_theme_color_override("font_color", Color("#b5c9e3"))
	ui_layer.add_child(stats)

	relic_label = Label.new()
	relic_label.position = Vector2(34, 164)
	relic_label.size = Vector2(1000, 24)
	relic_label.add_theme_font_size_override("font_size", 14)
	relic_label.add_theme_color_override("font_color", Color("#d8c6ff"))
	ui_layer.add_child(relic_label)
	_update_relic_hud()

	gold_label = Label.new()
	gold_label.position = Vector2(1040, 24)
	gold_label.add_theme_font_size_override("font_size", 18)
	gold_label.add_theme_color_override("font_color", Color("#ffd58a"))
	ui_layer.add_child(gold_label)
	_update_gold_hud()

	weapon_label = Label.new()
	weapon_label.position = Vector2(1040, 54)
	weapon_label.size = Vector2(220, 54)
	weapon_label.add_theme_font_size_override("font_size", 14)
	weapon_label.add_theme_color_override("font_color", Color("#78d7ff"))
	weapon_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ui_layer.add_child(weapon_label)
	_update_weapon_hud()

	health_label = Label.new()
	health_label.position = Vector2(34, 126)
	health_label.add_theme_font_size_override("font_size", 18)
	health_label.add_theme_color_override("font_color", Color("#8ee3b2"))
	ui_layer.add_child(health_label)

	var ability := Label.new()
	ability.text = "Habilidade: %s — %s" % [str(data.get("ability_name")), str(data.get("ability_description"))]
	ability.position = Vector2(34, 98)
	ability.add_theme_font_size_override("font_size", 15)
	ability.add_theme_color_override("font_color", Color("#b5c9e3"))
	ability.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ability.size = Vector2(900, 48)
	ui_layer.add_child(ability)

	if GameState.hints_enabled:
		var hint := Label.new()
		hint.text = "Andar: A/D ou setas   •   Pular: espaço   •   Atacar: J/K   •   Habilidade: L"
		hint.position = Vector2(34, 145)
		hint.add_theme_font_size_override("font_size", 15)
		hint.add_theme_color_override("font_color", Color("#b5c9e3"))
		ui_layer.add_child(hint)

func _update_relic_hud() -> void:
	if is_instance_valid(relic_label):
		var names := " • ".join(PackedStringArray(GameState.run_relics))
		relic_label.text = "RELÍQUIAS (%d/6): %s" % [GameState.run_relics.size(), names if not names.is_empty() else "Nenhuma"]

func _update_gold_hud() -> void:
	if is_instance_valid(gold_label):
		gold_label.text = "OURO: %d" % GameState.run_gold

func _on_run_gold_changed(value: int) -> void:
	_update_gold_hud()

func _on_weapon_changed(weapon_name: String) -> void:
	if is_instance_valid(player):
		player.apply_weapon(weapon_name)
	_update_weapon_hud()

func _update_weapon_hud() -> void:
	if not is_instance_valid(weapon_label):
		return
	var data: Dictionary = preload("res://weapon_system.gd").get_weapon(GameState.current_weapon_name)
	weapon_label.text = "ARMA: %s\n%s" % [GameState.current_weapon_name, str(data.get("rarity", ""))]

func _on_player_health_changed(current: int, maximum: int) -> void:
	if is_instance_valid(health_label):
		health_label.text = "VIDA: %d / %d" % [current, maximum]

func _speed_label(value: float) -> String:
	if value <= 200.0:
		return "Lenta"
	if value >= 300.0:
		return "Rápida"
	return "Normal"

func _attack_label(interval: float) -> String:
	if interval <= 0.3:
		return "Muito rápido"
	if interval >= 0.9:
		return "Lento"
	return "Rápido"

func activate_room(area_number: int) -> void:
	var room: Dictionary = LevelDesign.get_room_definition(GameState.current_region_id, area_number)
	active_room_id = str(room.get("id", ""))
	for old in get_tree().get_nodes_in_group("room_geometry"):
		if is_instance_valid(old):
			old.queue_free()
	_add_platform(Vector2(640, 660), Vector2(1280, 120), FLOOR_COLOR)
	for platform in room.get("platforms", []):
		_add_platform(platform["position"], platform["size"], Color("#596b4d"))
	# Cristais e gemas CC0 como coletas de ouro, sem alterar a física das plataformas.
	var platform_list: Array = room.get("platforms", [])
	for index in range(platform_list.size()):
		var platform: Dictionary = platform_list[index]
		var pickup := CollectiblePickupScript.new()
		pickup.value = 5 if index < platform_list.size() - 1 else 10
		pickup.pickup_texture = BLUE_CRYSTAL_TEXTURE if index < platform_list.size() - 1 else GREEN_GEM_TEXTURE
		var platform_position: Vector2 = platform["position"]
		var platform_size: Vector2 = platform["size"]
		pickup.position = Vector2(
			platform_position.x,
			platform_position.y - platform_size.y * 0.5 - 22.0
		)
		pickup.z_index = 6
		add_child(pickup)
	if is_instance_valid(player):
		var entry: Vector2 = room.get("entry", Vector2(140, 590))
		player.position = entry
		player.set_safe_spawn_position(entry)

func _add_platform(pos: Vector2, size: Vector2, color: Color) -> void:
	var body := StaticBody2D.new()
	body.add_to_group("room_geometry")
	body.add_to_group("ground")
	# Colisão explícita: camada 1 é o cenário, detectada pela máscara do jogador.
	body.collision_layer = 1
	body.collision_mask = 0
	body.position = pos
	body.z_index = -5
	body.z_as_relative = false
	var shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = size
	shape.shape = rectangle
	body.add_child(shape)
	var visual := Polygon2D.new()
	visual.name = "StoneBody"
	visual.polygon = PackedVector2Array([
		Vector2(-size.x / 2, -size.y / 2), Vector2(size.x / 2, -size.y / 2),
		Vector2(size.x / 2, size.y / 2), Vector2(-size.x / 2, size.y / 2)
	])
	visual.color = color
	body.add_child(visual)
	var grass := Polygon2D.new()
	grass.name = "GrassTop"
	grass.polygon = PackedVector2Array([
		Vector2(-size.x / 2, -size.y / 2), Vector2(size.x / 2, -size.y / 2),
		Vector2(size.x / 2, -size.y / 2 + 9), Vector2(-size.x / 2, -size.y / 2 + 9)
	])
	grass.color = Color("#78a84e")
	body.add_child(grass)
	var soil_edge := Polygon2D.new()
	soil_edge.name = "SoilEdge"
	soil_edge.polygon = PackedVector2Array([
		Vector2(-size.x / 2, -size.y / 2 + 9), Vector2(size.x / 2, -size.y / 2 + 9),
		Vector2(size.x / 2, -size.y / 2 + 14), Vector2(-size.x / 2, -size.y / 2 + 14)
	])
	soil_edge.color = Color("#a2c66b")
	body.add_child(soil_edge)
	# Tile art CC0 (Kenney Simplified Platformer), 16x16.
	# A camada é apenas visual; a colisão continua sendo o RectangleShape2D acima.
	var art_texture: Texture2D = load("res://assets/environment/kenney_platformer/platformPack_tilesheet.png")
	if art_texture != null:
		var atlas := TileSetAtlasSource.new()
		atlas.texture = art_texture
		atlas.texture_region_size = Vector2i(16, 16)
		atlas.create_tile(Vector2i(0, 0))
		var art_set := TileSet.new()
		art_set.tile_size = Vector2i(16, 16)
		art_set.add_source(atlas, 0)
		var art_layer := TileMapLayer.new()
		art_layer.name = "ImportedArtTiles"
		art_layer.tile_set = art_set
		art_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		art_layer.position = Vector2(-size.x * 0.5, -size.y * 0.5)
		art_layer.z_index = 2
		for tile_x in range(ceili(size.x / 16.0)):
			art_layer.set_cell(Vector2i(tile_x, 0), 0, Vector2i(0, 0))
		body.add_child(art_layer)
	for index in range(maxi(2, int(size.x / 115.0))):
		var detail := Polygon2D.new()
		var x := -size.x / 2 + 28.0 + float(index) * 105.0
		detail.polygon = PackedVector2Array([
			Vector2(x, -size.y / 2 + 22), Vector2(x + 22, -size.y / 2 + 19),
			Vector2(x + 36, -size.y / 2 + 25), Vector2(x + 12, -size.y / 2 + 29)
		])
		detail.color = Color("#263f3d", 0.55)
		body.add_child(detail)
	add_child(body)

func _add_boundary_wall(pos: Vector2, size: Vector2, side: int) -> void:
	# Barreira física contínua: o visual orgânico é separado da colisão.
	var wall := StaticBody2D.new()
	wall.name = "OrganicArenaWallLeft" if side < 0 else "OrganicArenaWallRight"
	wall.add_to_group("arena_boundary")
	wall.collision_layer = 1
	wall.collision_mask = 0
	wall.position = pos
	var shape := CollisionShape2D.new()
	shape.name = "SolidCollision"
	var rectangle := RectangleShape2D.new()
	rectangle.size = size
	shape.shape = rectangle
	wall.add_child(shape)

	# Silhueta de rocha/raízes na borda interna da arena.
	var edge := Polygon2D.new()
	edge.name = "OrganicStoneWall"
	if side < 0:
		edge.polygon = PackedVector2Array([
			Vector2(-18, -450), Vector2(22, -450), Vector2(30, -390),
			Vector2(18, -330), Vector2(34, -270), Vector2(20, -205),
			Vector2(32, -145), Vector2(18, -80), Vector2(30, -20),
			Vector2(18, 45), Vector2(34, 105), Vector2(18, 170),
			Vector2(30, 235), Vector2(18, 300), Vector2(30, 365),
			Vector2(18, 450), Vector2(-18, 450)
		])
	else:
		edge.polygon = PackedVector2Array([
			Vector2(18, -450), Vector2(-22, -450), Vector2(-30, -390),
			Vector2(-18, -330), Vector2(-34, -270), Vector2(-20, -205),
			Vector2(-32, -145), Vector2(-18, -80), Vector2(-30, -20),
			Vector2(-18, 45), Vector2(-34, 105), Vector2(-18, 170),
			Vector2(-30, 235), Vector2(-18, 300), Vector2(-30, 365),
			Vector2(-18, 450), Vector2(18, 450)
		])
	edge.color = Color("#263b3a")
	edge.z_index = -4
	wall.add_child(edge)

	# Raízes sobrepostas dão leitura orgânica sem alterar a hitbox.
	for index in range(5):
		var root := Polygon2D.new()
		var y := -330.0 + float(index) * 165.0
		if side < 0:
			root.polygon = PackedVector2Array([
				Vector2(8, y - 10), Vector2(62, y + 8),
				Vector2(74, y + 18), Vector2(55, y + 20),
				Vector2(8, y + 5)
			])
		else:
			root.polygon = PackedVector2Array([
				Vector2(-8, y - 10), Vector2(-62, y + 8),
				Vector2(-74, y + 18), Vector2(-55, y + 20),
				Vector2(-8, y + 5)
			])
		root.color = Color("#405448")
		root.z_index = -3
		wall.add_child(root)
	add_child(wall)

func _build_player() -> void:
	var data := _get_selected_data()
	player = CharacterBody2D.new()
	player.set_script(PlayerScript)
	# Nasce apoiado no piso principal, dentro dos limites da arena.
	player.position = Vector2(140, 610)
	player.z_index = 5
	player.z_as_relative = false
	player.add_to_group("player")

	var collision := CollisionShape2D.new()
	var capsule := CapsuleShape2D.new()
	capsule.radius = 17.0
	capsule.height = 58.0
	collision.shape = capsule
	player.add_child(collision)

	var visual := Polygon2D.new()
	visual.name = "Visual"
	visual.polygon = PackedVector2Array([
		Vector2(-18, -28), Vector2(18, -28), Vector2(15, 20),
		Vector2(27, 28), Vector2(-27, 28), Vector2(-15, 20)
	])
	visual.color = data.get("primary_color")
	player.add_child(visual)

	var hood := Polygon2D.new()
	hood.polygon = PackedVector2Array([
		Vector2(-18, -24), Vector2(0, -43), Vector2(18, -24),
		Vector2(12, -8), Vector2(-12, -8)
	])
	hood.color = data.get("secondary_color")
	player.add_child(hood)
	add_child(player)
	if is_instance_valid(parallax_backdrop):
		parallax_backdrop.configure(player, GameState.current_region_id)
	player.apply_character_data(data)
	player.apply_weapon(GameState.current_weapon_name)
	_update_weapon_hud()
	player.health_changed.connect(_on_player_health_changed)
	player.died.connect(_on_player_died)
	_on_player_health_changed(player.current_health, player.max_health)

func _build_enemy(kind: String, spawn_position: Vector2) -> void:
	var enemy := CharacterBody2D.new()
	enemy.set_script(EnemyScript)
	enemy.enemy_kind = kind
	enemy.position = spawn_position
	add_child(enemy)

func _build_touch_controls() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	left_button = _make_button(layer, "◀", Vector2(28, -112), Vector2(86, 76), "left")
	right_button = _make_button(layer, "▶", Vector2(124, -112), Vector2(86, 76), "right")
	jump_button = _make_button(layer, "PULAR", Vector2(-118, -112), Vector2(104, 76), "jump")
	attack_button = _make_button(layer, "ATACAR", Vector2(-238, -112), Vector2(108, 76), "attack")
	skill_button = _make_button(layer, "HABILIDADE", Vector2(-358, -112), Vector2(112, 76), "skill")

func _make_button(layer: CanvasLayer, caption: String, offset: Vector2, size: Vector2, action: String) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = size
	button.add_theme_font_size_override("font_size", 15 if action == "skill" else 22)
	button.anchor_left = 0.0 if action != "jump" and action != "attack" and action != "skill" else 1.0
	button.anchor_right = button.anchor_left
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.offset_left = offset.x
	button.offset_right = offset.x + size.x
	button.offset_top = offset.y
	button.offset_bottom = offset.y + size.y
	button.button_down.connect(_press_action.bind(action))
	button.button_up.connect(_release_action.bind(action))
	layer.add_child(button)
	return button

func _press_action(action: String) -> void:
	var mapped := "move_left" if action == "left" else ("move_right" if action == "right" else ("jump" if action == "jump" else ("skill" if action == "skill" else "attack")))
	Input.action_press(mapped)

func _release_action(action: String) -> void:
	var mapped := "move_left" if action == "left" else ("move_right" if action == "right" else ("jump" if action == "jump" else ("skill" if action == "skill" else "attack")))
	Input.action_release(mapped)

func _build_route_panel() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 3
	add_child(layer)
	route_panel = PanelContainer.new()
	route_panel.visible = false
	route_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	route_panel.position = Vector2(-230, -170)
	route_panel.custom_minimum_size = Vector2(460, 340)
	layer.add_child(route_panel)

func show_route_choice() -> void:
	var region := RegionCatalog.get_region(GameState.current_region_id)
	var routes: Array = GameState.get_available_routes()
	var rewards: Array = RegionCatalog.get_reward_options(GameState.current_region_id)
	if routes.is_empty():
		_show_final_reward_choice()
		return
	for child in route_panel.get_children():
		child.queue_free()
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 14)
	route_panel.add_child(content)
	var heading := Label.new()
	heading.text = "CHEFE DERROTADO! ESCOLHA SUA RECOMPENSA"
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(heading)
	for index in range(rewards.size()):
		var reward_name := str(rewards[index])
		var route_id := int(routes[min(index, routes.size() - 1)])
		var button := Button.new()
		button.text = "%s  →  Região %02d: %s" % [reward_name, route_id, RegionCatalog.get_region_name(route_id)]
		button.custom_minimum_size = Vector2(420, 62)
		button.pressed.connect(_on_reward_route_selected.bind(reward_name, route_id))
		content.add_child(button)
	var shop_button := Button.new()
	shop_button.text = "ABRIR LOJA — relíquias por 30 ouro"
	shop_button.custom_minimum_size = Vector2(420, 48)
	shop_button.pressed.connect(_open_shop)
	content.add_child(shop_button)
	var rest_button := Button.new()
	rest_button.text = "DESCANSAR — recuperar 40 de vida (15 ouro)"
	rest_button.custom_minimum_size = Vector2(420, 48)
	rest_button.pressed.connect(_buy_rest)
	content.add_child(rest_button)
	route_panel.visible = true

func show_area_event(area_number: int) -> void:
	if not is_instance_valid(route_panel):
		return
	if is_instance_valid(player):
		player.set_physics_process(false)
	for child in route_panel.get_children():
		child.queue_free()
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	route_panel.add_child(content)
	var heading := Label.new()
	heading.text = "SALA DE EVENTO — ÁREA %d" % area_number
	content.add_child(heading)
	var description := Label.new()
	description.text = "Você encontra um abrigo antigo. Escolha como aproveitar a pausa antes da próxima área."
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(description)
	var rest := Button.new()
	rest.text = "DESCANSAR — recuperar 25 de vida (12 ouro)"
	rest.disabled = GameState.run_gold < 12 or player.current_health >= player.max_health
	rest.pressed.connect(_resolve_area_event.bind("rest"))
	content.add_child(rest)
	var search := Button.new()
	search.text = "PROCURAR SUPRIMENTOS — ganhar 12 ouro"
	search.pressed.connect(_resolve_area_event.bind("search"))
	content.add_child(search)
	var continue_button := Button.new()
	continue_button.text = "SEGUIR SEM PARAR"
	continue_button.pressed.connect(_resolve_area_event.bind("continue"))
	content.add_child(continue_button)
	route_panel.visible = true
	await area_event_finished
	if is_instance_valid(player) and player.current_health > 0:
		player.set_physics_process(true)

func _resolve_area_event(choice: String) -> void:
	match choice:
		"rest":
			if GameState.spend_run_gold(12) and is_instance_valid(player):
				player.heal(25)
		"search":
			GameState.add_run_gold(12)
	route_panel.visible = false
	area_event_finished.emit()

func _buy_rest() -> void:
	if is_instance_valid(player) and player.current_health < player.max_health and GameState.spend_run_gold(15):
		player.heal(40)

func _open_shop() -> void:
	for child in route_panel.get_children():
		child.queue_free()
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 10)
	route_panel.add_child(content)
	var heading := Label.new()
	heading.text = "LOJA DE RELÍQUIAS — 30 OURO CADA"
	content.add_child(heading)
	var options: Array = RegionCatalog.get_reward_options(GameState.current_region_id)
	for item in options:
		var item_name := str(item)
		var buy_button := Button.new()
		buy_button.text = "%s — 30 ouro" % item_name
		buy_button.custom_minimum_size = Vector2(420, 48)
		buy_button.disabled = GameState.run_relics.has(item_name) or GameState.run_gold < 30
		buy_button.pressed.connect(_buy_shop_relic.bind(item_name))
		content.add_child(buy_button)
	var back_button := Button.new()
	back_button.text = "VOLTAR À ESCOLHA"
	back_button.pressed.connect(show_route_choice)
	content.add_child(back_button)

func _buy_shop_relic(item_name: String) -> void:
	if GameState.run_relics.has(item_name) or GameState.run_gold < 30:
		return
	if GameState.spend_run_gold(30):
		GameState.add_run_relic(item_name)
		_update_relic_hud()
		_open_shop()

func _on_player_died() -> void:
	if game_over_shown:
		return
	game_over_shown = true
	GameState.start_new_run()
	if is_instance_valid(campaign_director):
		campaign_director.stop()
	for child in route_panel.get_children():
		child.queue_free()
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 14)
	route_panel.add_child(content)
	var title := Label.new()
	title.text = "FIM DE JOGO — SUA JORNADA FOI INTERROMPIDA"
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(title)
	var retry := Button.new()
	retry.text = "COMEÇAR NOVA TENTATIVA"
	retry.custom_minimum_size = Vector2(420, 52)
	retry.pressed.connect(func():
		GameState.start_new_run()
		get_tree().reload_current_scene()
	)
	content.add_child(retry)
	var menu := Button.new()
	menu.text = "VOLTAR AO MENU"
	menu.custom_minimum_size = Vector2(420, 48)
	menu.pressed.connect(func(): get_tree().change_scene_to_file("res://Menu.tscn"))
	content.add_child(menu)
	route_panel.visible = true

func _on_reward_route_selected(reward_name: String, region_id: int) -> void:
	GameState.complete_current_region(reward_name)
	if GameState.choose_next_region(region_id):
		get_tree().reload_current_scene()

func _show_final_reward_choice() -> void:
	for child in route_panel.get_children():
		child.queue_free()
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 14)
	route_panel.add_child(content)
	var heading := Label.new()
	heading.text = "SOBERANO DO VAZIO DERROTADO — ESCOLHA A RELÍQUIA FINAL"
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(heading)
	for reward in RegionCatalog.get_reward_options(GameState.current_region_id):
		var reward_name := str(reward)
		var button := Button.new()
		button.text = reward_name
		button.custom_minimum_size = Vector2(420, 54)
		button.pressed.connect(_complete_campaign.bind(reward_name))
		content.add_child(button)
	route_panel.visible = true

func _complete_campaign(final_reward: String) -> void:
	GameState.complete_current_region(final_reward)
	_show_campaign_complete(final_reward)
func _show_campaign_complete(final_reward: String = "") -> void:
	for child in route_panel.get_children():
		child.queue_free()
	var content := VBoxContainer.new()
	route_panel.add_child(content)
	var label := Label.new()
	label.text = "CAMPANHA CONCLUÍDA! O Soberano do Vazio foi derrotado.\nRelíquia final: %s\nFragmentos de memória: %d\n\n%s" % [final_reward if not final_reward.is_empty() else "Nenhuma", GameState.memory_fragments, CampaignContent.get_character_ending(GameState.selected_class)]
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(label)
	var back_button := Button.new()
	back_button.text = "VOLTAR AO MENU"
	back_button.pressed.connect(func(): get_tree().change_scene_to_file("res://Menu.tscn"))
	content.add_child(back_button)
	route_panel.visible = true
