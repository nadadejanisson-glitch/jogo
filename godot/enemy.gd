extends CharacterBody2D

@export var max_health: int = 180
@export var move_speed: float = 95.0
@export var contact_damage: int = 18
@export var attack_distance: float = 58.0
@export var attack_cooldown_time: float = 1.4

var current_health: int = 180
var target: Node2D
var attack_cooldown: float = 0.0
var gravity: float = float(ProjectSettings.get_setting("physics/2d/default_gravity"))
var visual: Polygon2D
var health_bar: ColorRect
var health_fill: ColorRect

func _ready() -> void:
	current_health = max_health
	collision_layer = 2
	collision_mask = 1
	add_to_group("enemies")
	_build_visual()
	target = get_tree().get_first_node_in_group("player")

func _physics_process(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	if not is_instance_valid(target):
		target = get_tree().get_first_node_in_group("player")
	if is_instance_valid(target):
		var distance := global_position.distance_to(target.global_position)
		var direction := signf(target.global_position.x - global_position.x)
		if distance > attack_distance:
			velocity.x = direction * move_speed
			visual.scale.x = direction if direction != 0.0 else visual.scale.x
		else:
			velocity.x = 0.0
			if attack_cooldown <= 0.0 and target.has_method("receive_damage"):
				target.receive_damage(contact_damage)
				attack_cooldown = attack_cooldown_time
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * delta)
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity.y = 0.0
	move_and_slide()

func take_damage(amount: int) -> void:
	current_health = maxi(0, current_health - maxi(0, amount))
	_update_health_bar()
	if current_health <= 0:
		queue_free()

func _build_visual() -> void:
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(42, 54)
	collision.shape = shape
	add_child(collision)

	visual = Polygon2D.new()
	visual.name = "Visual"
	visual.polygon = PackedVector2Array([
		Vector2(-21, -27), Vector2(21, -27), Vector2(25, 12),
		Vector2(15, 27), Vector2(-15, 27), Vector2(-25, 12)
	])
	visual.color = Color("#bd5264")
	add_child(visual)

	var bar_back := ColorRect.new()
	bar_back.position = Vector2(-24, -42)
	bar_back.size = Vector2(48, 6)
	bar_back.color = Color("#392b3c")
	add_child(bar_back)
	health_fill = ColorRect.new()
	health_fill.position = Vector2(-24, -42)
	health_fill.size = Vector2(48, 6)
	health_fill.color = Color("#e66a72")
	add_child(health_fill)

func _update_health_bar() -> void:
	if health_fill:
		health_fill.size.x = 48.0 * float(current_health) / float(max_health)
