extends Node2D

const PlayerScript = preload("res://player.gd")
const SKY := Color("#101d36")
const FLOOR_COLOR := Color("#33465f")
const BLUE := Color("#5bc0ff")

var player: CharacterBody2D
var left_button: Button
var right_button: Button
var jump_button: Button

func _ready() -> void:
	_setup_input()
	_build_world()
	_build_player()
	_build_touch_controls()

func _setup_input() -> void:
	for action in ["move_left", "move_right", "jump"]:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
	_add_key("move_left", KEY_A)
	_add_key("move_left", KEY_LEFT)
	_add_key("move_right", KEY_D)
	_add_key("move_right", KEY_RIGHT)
	_add_key("jump", KEY_SPACE)
	_add_key("jump", KEY_W)
	_add_key("jump", KEY_UP)

func _add_key(action: String, key: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	InputMap.action_add_event(action, event)

func _build_world() -> void:
	var background := ColorRect.new()
	background.color = SKY
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background_layer := CanvasLayer.new()
	background_layer.layer = -1
	add_child(background_layer)
	background_layer.add_child(background)

	_add_platform(Vector2(640, 680), Vector2(1280, 80), FLOOR_COLOR)
	_add_platform(Vector2(410, 520), Vector2(230, 28), Color("#405d7d"))
	_add_platform(Vector2(790, 405), Vector2(230, 28), Color("#405d7d"))
	_add_platform(Vector2(1080, 295), Vector2(190, 28), Color("#405d7d"))

	var layer := CanvasLayer.new()
	layer.layer = 1
	add_child(layer)

	var title := Label.new()
	title.text = GameState.selected_class.to_upper() + " • TESTE DE MOVIMENTO"
	title.position = Vector2(32, 24)
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color("#e8f2ff"))
	layer.add_child(title)

	var hint := Label.new()
	hint.text = "Andar: A/D ou setas   •   Pular: espaço"
	hint.position = Vector2(34, 66)
	hint.add_theme_font_size_override("font_size", 17)
	hint.add_theme_color_override("font_color", Color("#b5c9e3"))
	layer.add_child(hint)

func _add_platform(pos: Vector2, size: Vector2, color: Color) -> void:
	var body := StaticBody2D.new()
	body.position = pos
	var shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = size
	shape.shape = rectangle
	body.add_child(shape)
	var visual := Polygon2D.new()
	visual.polygon = PackedVector2Array([
		Vector2(-size.x / 2, -size.y / 2), Vector2(size.x / 2, -size.y / 2),
		Vector2(size.x / 2, size.y / 2), Vector2(-size.x / 2, size.y / 2)
	])
	visual.color = color
	body.add_child(visual)
	add_child(body)

func _build_player() -> void:
	player = CharacterBody2D.new()
	player.set_script(PlayerScript)
	player.position = Vector2(140, 570)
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
	visual.color = GameState.get_class_color()
	player.add_child(visual)

	var hood := Polygon2D.new()
	hood.polygon = PackedVector2Array([
		Vector2(-18, -24), Vector2(0, -43), Vector2(18, -24),
		Vector2(12, -8), Vector2(-12, -8)
	])
	hood.color = Color("#c4b6ff")
	player.add_child(hood)
	add_child(player)

func _build_touch_controls() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	left_button = _make_button(layer, "◀", Vector2(28, -112), Vector2(86, 76), "left")
	right_button = _make_button(layer, "▶", Vector2(124, -112), Vector2(86, 76), "right")
	jump_button = _make_button(layer, "PULAR", Vector2(-118, -112), Vector2(104, 76), "jump")

func _make_button(layer: CanvasLayer, caption: String, offset: Vector2, size: Vector2, action: String) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = size
	button.add_theme_font_size_override("font_size", 22)
	button.anchor_left = 0.0 if action != "jump" else 1.0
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
	var mapped := "move_left" if action == "left" else ("move_right" if action == "right" else "jump")
	Input.action_press(mapped)

func _release_action(action: String) -> void:
	var mapped := "move_left" if action == "left" else ("move_right" if action == "right" else "jump")
	Input.action_release(mapped)
