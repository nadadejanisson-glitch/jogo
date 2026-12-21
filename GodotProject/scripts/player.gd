extends CharacterBody2D
class_name KaelPlayer

signal health_changed(value: int)
signal attacked

@export var move_speed: float = 260.0
@export var jump_velocity: float = -520.0
@export var max_health: int = 100

var health: int = 100
var move_axis: float = 0.0
var attack_cooldown: float = 0.0
var facing: int = 1
var gravity: float = 1400.0

func _ready() -> void:
	health = max_health
	collision_layer = 1
	collision_mask = 1
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(30, 54)
	shape.shape = rect
	shape.position = Vector2(0, -27)
	add_child(shape)
	queue_redraw()

func set_move_axis(value: float) -> void:
	move_axis = clampf(value, -1.0, 1.0)
	if absf(move_axis) > 0.1:
		facing = 1 if move_axis > 0.0 else -1
		queue_redraw()

func jump() -> void:
	if is_on_floor():
		velocity.y = jump_velocity

func attack() -> void:
	if attack_cooldown > 0.0:
		return
	attack_cooldown = 0.35
	attacked.emit()
	print("Ataque do personagem!")

func take_damage(amount: int) -> void:
	health = maxi(0, health - amount)
	health_changed.emit(health)

func _physics_process(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	velocity.x = move_axis * move_speed
	if not is_on_floor():
		velocity.y += gravity * delta
	move_and_slide()
	queue_redraw()

func _draw() -> void:
	# Placeholder temporario: Claude poderá substituir por sprites pixel art.
	draw_rect(Rect2(-13, -52, 26, 36), Color("#263b78"))
	draw_rect(Rect2(-10, -48, 20, 19), Color("#e8b58a"))
	draw_rect(Rect2(-12, -16, 10, 16), Color("#302b42"))
	draw_rect(Rect2(2, -16, 10, 16), Color("#302b42"))
	draw_rect(Rect2(7 if facing > 0 else -13, -44, 6, 5), Color("#ffffff"))
