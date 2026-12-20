extends Node2D

const WORLD_END := 2200.0
const FLOOR_Y := 475.0
const GRAVITY := 1500.0
const SPEED := 300.0
const JUMP_SPEED := -620.0

var player := Vector2(90, FLOOR_Y - 48)
var velocity := Vector2.ZERO
var camera_x := 0.0
var facing := 1
var on_ground := false
var coins := 0
var collected: Array[int] = []
var won := false
var left_down := false
var right_down := false
var jump_requested := false
var platforms := [
	Rect2(0, FLOOR_Y, WORLD_END, 200),
	Rect2(390, 390, 170, 22),
	Rect2(700, 330, 180, 22),
	Rect2(1030, 390, 180, 22),
	Rect2(1370, 325, 190, 22),
	Rect2(1700, 390, 180, 22)
]
var coin_positions := [
	Vector2(300, 420), Vector2(455, 345), Vector2(760, 285),
	Vector2(1110, 345), Vector2(1450, 280), Vector2(1780, 345)
]

func _ready() -> void:
	_make_touch_button("◀", Vector2(24, -94), func(): left_down = true, func(): left_down = false)
	_make_touch_button("▶", Vector2(112, -94), func(): right_down = true, func(): right_down = false)
	_make_touch_button("PULAR", Vector2(-130, -94), func(): jump_requested = true, func(): pass, true)
	queue_redraw()

func _make_touch_button(label_text: String, offset: Vector2, down: Callable, up: Callable, right_side := false) -> void:
	var button := Button.new()
	button.text = label_text
	button.custom_minimum_size = Vector2(82, 68)
	button.position = Vector2(get_viewport_rect().size.x + offset.x - 82 if right_side else offset.x, get_viewport_rect().size.y + offset.y)
	button.add_theme_font_size_override("font_size", 24)
	button.modulate = Color(1, 1, 1, 0.82)
	add_child(button)
	button.button_down.connect(down)
	button.button_up.connect(up)

func _physics_process(delta: float) -> void:
	if won:
		queue_redraw()
		return
	var direction := 0.0
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A) or left_down:
		direction -= 1.0
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D) or right_down:
		direction += 1.0
	velocity.x = direction * SPEED
	if direction != 0:
		facing = int(sign(direction))
	if (Input.is_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_UP) or jump_requested) and on_ground:
		velocity.y = JUMP_SPEED
		on_ground = false
	jump_requested = false
	velocity.y += GRAVITY * delta
	var old_y := player.y
	player.x = clampf(player.x + velocity.x * delta, 24.0, WORLD_END - 60.0)
	player.y += velocity.y * delta
	on_ground = false
	for platform in platforms:
		if player.x + 17 > platform.position.x and player.x - 17 < platform.end.x:
			if old_y + 24 <= platform.position.y and player.y + 24 >= platform.position.y and velocity.y >= 0:
				player.y = platform.position.y - 24
				velocity.y = 0
				on_ground = true
	if player.y > 700:
		player = Vector2(maxf(90, player.x - 100), FLOOR_Y - 48)
		velocity = Vector2.ZERO
	for i in range(coin_positions.size()):
		if not collected.has(i) and player.distance_to(coin_positions[i]) < 38:
			collected.append(i)
			coins += 1
	if player.x > WORLD_END - 150:
		won = true
	camera_x = clampf(player.x - 300, 0, WORLD_END - 960)
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(960, 540)), Color("#79c8df"))
	draw_set_transform(Vector2(-camera_x * 0.25, 0))
	for i in range(9):
		var x := float(i) * 300
		draw_colored_polygon(PackedVector2Array([Vector2(x, 390), Vector2(x + 130, 170), Vector2(x + 270, 390)]), Color("#579b83"))
		draw_colored_polygon(PackedVector2Array([Vector2(x + 90, 390), Vector2(x + 230, 210), Vector2(x + 360, 390)]), Color("#3f806e"))
	draw_set_transform(Vector2(-camera_x, 0))
	for i in range(18):
		var tx := float(i) * 145 + 35
		draw_rect(Rect2(tx, 350, 18, 125), Color("#76513b"))
		draw_circle(Vector2(tx + 9, 330), 53, Color("#26734c"))
		draw_circle(Vector2(tx - 18, 345), 35, Color("#328958"))
	for platform in platforms:
		draw_rect(platform, Color("#60452f"))
		draw_rect(Rect2(platform.position.x, platform.position.y, platform.size.x, 9), Color("#69a84f"))
	for i in range(coin_positions.size()):
		if not collected.has(i):
			draw_circle(coin_positions[i], 13, Color("#ffdb45"))
			draw_circle(coin_positions[i], 7, Color("#fff2a0"))
	_draw_hero()
	draw_rect(Rect2(WORLD_END - 115, FLOOR_Y - 150, 18, 150), Color("#e9e7db"))
	draw_rect(Rect2(WORLD_END - 97, FLOOR_Y - 150, 75, 42), Color("#287bd1"))
	draw_string(ThemeDB.fallback_font, Vector2(20 + camera_x, 38), "MOEDAS: " + str(coins), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color.WHITE)
	draw_set_transform(Vector2.ZERO)
	if won:
		draw_rect(Rect2(180, 170, 600, 190), Color(0.04, 0.12, 0.2, 0.92))
		draw_string(ThemeDB.fallback_font, Vector2(330, 245), "FASE CONCLUIDA!", HORIZONTAL_ALIGNMENT_LEFT, -1, 38, Color("#ffe27a"))
		draw_string(ThemeDB.fallback_font, Vector2(335, 295), "Moedas: " + str(coins), HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color.WHITE)

func _draw_hero() -> void:
	draw_rect(Rect2(player.x - 17, player.y - 24, 34, 43), Color("#1765b5"))
	draw_rect(Rect2(player.x - 14, player.y - 42, 28, 25), Color("#2d8be0"))
	draw_rect(Rect2(player.x - 12, player.y - 35, 24, 8), Color("#d9efff"))
	draw_rect(Rect2(player.x - 14, player.y + 16, 11, 10), Color("#172d4a"))
	draw_rect(Rect2(player.x + 3, player.y + 16, 11, 10), Color("#172d4a"))
	var sword_start := Vector2(player.x + facing * 13, player.y - 7)
	draw_line(sword_start, sword_start + Vector2(facing * 38, -23), Color("#9ce8ff"), 7)
	draw_line(sword_start + Vector2(facing * 38, -23), sword_start + Vector2(facing * 38, -23), Color.WHITE, 3)
