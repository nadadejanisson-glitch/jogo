extends Area2D

var value := 1
var age := 0.0

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	var shape_node := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 12
	shape_node.shape = shape
	add_child(shape_node)
	var visual := Polygon2D.new()
	visual.polygon = PackedVector2Array([Vector2(0,-9),Vector2(7,-2),Vector2(4,8),Vector2(-4,8),Vector2(-7,-2)])
	visual.color = Color("#62f5a2")
	add_child(visual)
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	age += delta
	var player := get_tree().get_first_node_in_group("player")
	if is_instance_valid(player) and global_position.distance_to(player.global_position) < float(get_tree().current_scene.get("pickup_radius")):
		global_position = global_position.move_toward(player.global_position, 360.0*delta)
	if age > 45.0:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var main := get_tree().current_scene
		if main.has_method("collect_xp"):
			main.collect_xp(value)
		queue_free()
