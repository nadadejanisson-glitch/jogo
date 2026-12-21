extends Node2D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
var player: KaelPlayer
var status_label: Label
var enemy: Node2D
var enemy_health: int = 3

func _ready() -> void:
	_build_world()
	_build_player()
	_build_hud()

func _build_world() -> void:
	RenderingServer.set_default_clear_color(Color("#18243d"))
	_add_platform(Vector2(480, 510), Vector2(1100, 60), Color("#46506b"))
	_add_platform(Vector2(300, 390), Vector2(190, 24), Color("#68718b"))
	_add_platform(Vector2(650, 315), Vector2(190, 24), Color("#68718b"))
	_add_platform(Vector2(850, 430), Vector2(160, 24), Color("#68718b"))
	enemy = Node2D.new()
	enemy.position = Vector2(690, 275)
	add_child(enemy)
	enemy.draw.connect(_draw_enemy.bind(enemy))

func _draw_enemy(target: Node2D) -> void:
	target.draw_rect(Rect2(-16, -32, 32, 32), Color("#b74b59"))
	target.draw_rect(Rect2(-10, -24, 5, 5), Color.WHITE)
	target.draw_rect(Rect2(5, -24, 5, 5), Color.WHITE)

func _add_platform(pos: Vector2, size: Vector2, color: Color) -> void:
	var body := StaticBody2D.new()
	body.position = pos
	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = size
	shape_node.shape = shape
	body.add_child(shape_node)
	var visual := Polygon2D.new()
	visual.polygon = PackedVector2Array([
		Vector2(-size.x / 2, -size.y / 2),
		Vector2(size.x / 2, -size.y / 2),
		Vector2(size.x / 2, size.y / 2),
		Vector2(-size.x / 2, size.y / 2)
	])
	visual.color = color
	body.add_child(visual)
	add_child(body)

func _build_player() -> void:
	player = PLAYER_SCRIPT.new()
	player.position = Vector2(120, 420)
	add_child(player)
	player.attacked.connect(_on_player_attack)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	status_label = Label.new()
	status_label.text = "GUERREIRO KAEL  |  INIMIGOS: 1"
	status_label.position = Vector2(20, 14)
	status_label.add_theme_font_size_override("font_size", 22)
	layer.add_child(status_label)

	_make_button(layer, "◀", Vector2(24, 430), Vector2(76, 76), func(): player.set_move_axis(-1.0), func(): player.set_move_axis(0.0))
	_make_button(layer, "▶", Vector2(112, 430), Vector2(76, 76), func(): player.set_move_axis(1.0), func(): player.set_move_axis(0.0))
	_make_button(layer, "PULAR", Vector2(690, 430), Vector2(104, 76), func(): player.jump(), func(): pass)
	_make_button(layer, "ATACAR", Vector2(810, 430), Vector2(126, 76), func(): _attack(), func(): pass)

func _make_button(layer: CanvasLayer, caption: String, pos: Vector2, size: Vector2, on_down: Callable, on_up: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.position = pos
	button.size = size
	button.add_theme_font_size_override("font_size", 20)
	button.button_down.connect(on_down)
	button.button_up.connect(on_up)
	layer.add_child(button)

func _attack() -> void:
	player.attack()

func _on_player_attack() -> void:
	if is_instance_valid(enemy) and player.global_position.distance_to(enemy.global_position) < 115:
		enemy_health -= 1
		if enemy_health <= 0:
			enemy.queue_free()
			status_label.text = "INIMIGO DERROTADO!"
		else:
			status_label.text = "INIMIGO ATINGIDO! VIDA: %d" % enemy_health
	else:
		status_label.text = "ATAQUE!"

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_A or event.keycode == KEY_LEFT:
			player.set_move_axis(-1.0)
		elif event.keycode == KEY_D or event.keycode == KEY_RIGHT:
			player.set_move_axis(1.0)
		elif event.keycode == KEY_SPACE or event.keycode == KEY_W:
			player.jump()
		elif event.keycode == KEY_J:
			player.attack()
	elif event is InputEventKey and not event.pressed:
		if event.keycode in [KEY_A, KEY_D, KEY_LEFT, KEY_RIGHT]:
			player.set_move_axis(0.0)
