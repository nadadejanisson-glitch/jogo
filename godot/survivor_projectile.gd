extends Area2D

var direction := Vector2.RIGHT
var speed := 620.0
var damage := 24
var lifetime := 1.1

func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	var shape_node := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 7
	shape_node.shape = shape
	add_child(shape_node)
	var visual := Polygon2D.new()
	visual.polygon = PackedVector2Array([Vector2(0,-6),Vector2(10,0),Vector2(0,6),Vector2(-10,0)])
	visual.color = Color("#8ce5ff")
	add_child(visual)
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	if speed <= 0.0:
		for enemy in get_tree().get_nodes_in_group("survivor_enemies"):
			if is_instance_valid(enemy) and global_position.distance_to(enemy.global_position) <= float(get_meta("area_radius", 0.0)):
				enemy.take_damage(damage)
		queue_free()
		return
	global_position += direction * speed * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("survivor_enemies") and body.has_method("take_damage"):
		body.take_damage(damage)
		queue_free()
