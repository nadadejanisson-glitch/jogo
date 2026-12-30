extends CharacterBody2D

const GemScript = preload("res://survivor_gem.gd")
var health := 52
var speed := 92.0
var damage := 8
var player: Node2D
var hit_cooldown := 0.0

func _ready() -> void:
	add_to_group("survivor_enemies")
	collision_layer = 2
	collision_mask = 0
	var shape_node := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 16
	shape_node.shape = shape
	add_child(shape_node)
	var visual := Polygon2D.new()
	visual.polygon = PackedVector2Array([Vector2(0,-19),Vector2(17,-5),Vector2(13,15),Vector2(-13,15),Vector2(-17,-5)])
	visual.color = Color("#d45b68")
	add_child(visual)
	player = get_tree().get_first_node_in_group("player")

func _physics_process(delta: float) -> void:
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player")
		return
	var direction := global_position.direction_to(player.global_position)
	velocity = direction * speed
	move_and_slide()
	hit_cooldown = maxf(0.0, hit_cooldown-delta)
	if global_position.distance_to(player.global_position) < 34.0 and hit_cooldown <= 0.0:
		if player.has_method("receive_damage"):
			player.receive_damage(damage)
		hit_cooldown = 0.85
		if player.health <= 0:
			get_tree().call_deferred("reload_current_scene")

func take_damage(amount: int) -> void:
	health -= amount
	if health <= 0:
		var gem := GemScript.new()
		gem.global_position = global_position
		get_tree().current_scene.add_child(gem)
		queue_free()
