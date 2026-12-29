extends Area2D
class_name CollectiblePickup

@export var value: int = 5
@export var pickup_texture: Texture2D
@export var lifetime: float = 0.0

var bob_time: float = 0.0
var base_y: float = 0.0

func _ready() -> void:
	base_y = position.y
	collision_layer = 0
	collision_mask = 4
	add_to_group("room_pickups")
	add_to_group("room_geometry")
	body_entered.connect(_on_body_entered)

	var hitbox := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 15.0
	hitbox.shape = circle
	add_child(hitbox)

	var sprite := Sprite2D.new()
	sprite.name = "CollectibleSprite"
	sprite.texture = pickup_texture
	sprite.scale = Vector2(1.5, 1.5)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)

	var glow := Polygon2D.new()
	var points := PackedVector2Array()
	for index in range(12):
		var angle := TAU * float(index) / 12.0
		points.append(Vector2(cos(angle), sin(angle)) * 17.0)
	glow.polygon = points
	glow.color = Color(0.35, 0.85, 1.0, 0.12)
	glow.z_index = -1
	add_child(glow)

func _process(delta: float) -> void:
	bob_time += delta
	position.y = base_y + sin(bob_time * 3.2) * 5.0
	if lifetime > 0.0:
		lifetime -= delta
		if lifetime <= 0.0:
			queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameState.add_run_gold(value)
		queue_free()
