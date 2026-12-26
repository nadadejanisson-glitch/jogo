extends Area2D

@export var speed: float = 520.0
@export var damage: int = 20
@export var lifetime: float = 2.5
@export var direction: Vector2 = Vector2.RIGHT

func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	body_entered.connect(_on_body_entered)
	var hitbox := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 10.0
	hitbox.shape = circle
	add_child(hitbox)
	var visual := Polygon2D.new()
	var points := PackedVector2Array()
	for index in range(8):
		var angle := TAU * float(index) / 8.0
		points.append(Vector2(cos(angle), sin(angle)) * 9.0)
	visual.polygon = points
	visual.color = Color("#78d7ff")
	add_child(visual)

func _physics_process(delta: float) -> void:
	global_position += direction.normalized() * speed * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemies") and body.has_method("take_damage"):
		body.take_damage(damage)
		queue_free()
