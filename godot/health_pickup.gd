extends Area2D

@export var heal_amount: int = 25
@export var lifetime: float = 12.0

var bob_time: float = 0.0
var base_y: float = 0.0

func _ready() -> void:
	base_y = position.y
	collision_layer = 0
	collision_mask = 1
	body_entered.connect(_on_body_entered)
	var hitbox := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 18.0
	hitbox.shape = circle
	add_child(hitbox)
	var glow := Polygon2D.new()
	var points := PackedVector2Array()
	for i in range(8):
		var angle := TAU * float(i) / 8.0
		points.append(Vector2(cos(angle), sin(angle)) * 13.0)
	glow.polygon = points
	glow.color = Color("#62f58a")
	add_child(glow)
	var core := Polygon2D.new()
	core.polygon = PackedVector2Array([Vector2(0,-9), Vector2(4,-3), Vector2(9,0), Vector2(4,3), Vector2(0,9), Vector2(-4,3), Vector2(-9,0), Vector2(-4,-3)])
	core.color = Color("#d9ffad")
	add_child(core)

func _process(delta: float) -> void:
	bob_time += delta
	position.y = base_y + sin(bob_time * 3.0) * 6.0
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and body.has_method("heal"):
		body.heal(heal_amount)
		queue_free()
