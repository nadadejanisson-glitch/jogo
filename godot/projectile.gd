extends Area2D

@export var speed: float = 300.0
@export var damage: int = 8
@export var lifetime: float = 3.0

var direction: Vector2 = Vector2.LEFT
var homing_target: Node2D
var homing_strength: float = 0.0

func _ready() -> void:
	add_to_group("enemy_projectiles")
	collision_layer = 0
	collision_mask = 1
	body_entered.connect(_on_body_entered)

	var hitbox := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 8.0
	hitbox.shape = circle
	add_child(hitbox)

	var visual := Polygon2D.new()
	var points := PackedVector2Array()
	for i in range(8):
		var angle := TAU * float(i) / 8.0
		points.append(Vector2(cos(angle), sin(angle)) * 7.0)
	visual.polygon = points
	visual.color = Color("#d9b66f")
	add_child(visual)

func _physics_process(delta: float) -> void:
	if homing_strength > 0.0 and is_instance_valid(homing_target):
		var desired := (homing_target.global_position - global_position).normalized()
		direction = direction.normalized().lerp(desired, clampf(homing_strength * delta, 0.0, 1.0)).normalized()
	global_position += direction.normalized() * speed * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and body.has_method("receive_damage"):
		body.receive_damage(damage)
		queue_free()
