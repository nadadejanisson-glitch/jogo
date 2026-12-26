extends CharacterBody2D

const ProjectileScript = preload("res://projectile.gd")

@export_enum("Normal", "Rapido", "Brutamontes", "Voador", "Saltador", "Guardiao", "SlimeMusgoso", "GoblinBatedor", "LoboCinzento", "CogumeloEsporifero", "RastejanteMusgo", "ArqueiroEspinhoSeco", "VespaZumbidora", "FlorCarnivora", "GuardiaoTronco") var enemy_kind: String = "Normal"
@export var max_health: int = 180
@export var move_speed: float = 95.0
@export var contact_damage: int = 18
@export var attack_distance: float = 58.0
@export var attack_cooldown_time: float = 1.4
@export var campaign_display_name: String = ""

var current_health: int = 180
var body_size := Vector2(42, 54)
var body_color := Color("#bd5264")
var target: Node2D
var attack_cooldown: float = 0.0
var jump_cooldown: float = 0.0
var hover_time: float = 0.0
var gravity: float = float(ProjectSettings.get_setting("physics/2d/default_gravity"))
var visual: Polygon2D
var health_fill: ColorRect
var uses_projectiles: bool = false
var projectile_speed: float = 300.0
var preferred_distance: float = 150.0

func _ready() -> void:
	_apply_archetype()
	current_health = max_health
	collision_layer = 2
	collision_mask = 1
	add_to_group("enemies")
	_build_visual()
	target = get_tree().get_first_node_in_group("player")

func _physics_process(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	jump_cooldown = maxf(0.0, jump_cooldown - delta)
	hover_time += delta
	if not is_instance_valid(target):
		target = get_tree().get_first_node_in_group("player")

	if is_instance_valid(target):
		var horizontal_distance := target.global_position.x - global_position.x
		var distance := absf(horizontal_distance)
		var direction := signf(horizontal_distance)
		if direction != 0.0:
			visual.scale.x = direction

		if uses_projectiles:
			if distance > attack_distance:
				velocity.x = direction * move_speed
			elif distance < preferred_distance and move_speed > 0.0:
				velocity.x = -direction * move_speed
			else:
				velocity.x = 0.0
			if distance <= attack_distance and attack_cooldown <= 0.0:
				_fire_projectile()
				attack_cooldown = attack_cooldown_time
		else:
			if distance > attack_distance:
				velocity.x = 0.0 if enemy_kind == "FlorCarnivora" else direction * move_speed
			else:
				velocity.x = 0.0
				if attack_cooldown <= 0.0 and target.has_method("receive_damage"):
					target.receive_damage(contact_damage)
					attack_cooldown = attack_cooldown_time
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * delta)

	if enemy_kind == "Voador" or enemy_kind == "VespaZumbidora":
		velocity.y = sin(hover_time * 3.0) * (35.0 if enemy_kind == "Voador" else 48.0)
	elif not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity.y = 0.0
		if enemy_kind == "Saltador" and jump_cooldown <= 0.0 and is_instance_valid(target):
			velocity.y = -430.0
			jump_cooldown = 1.5
	move_and_slide()

func _fire_projectile() -> void:
	if not is_instance_valid(target):
		return
	var projectile := ProjectileScript.new()
	projectile.damage = contact_damage
	projectile.speed = projectile_speed
	projectile.direction = (target.global_position - global_position).normalized()
	projectile.global_position = global_position + Vector2(0.0, -body_size.y * 0.25)
	get_tree().current_scene.add_child(projectile)

func take_damage(amount: int) -> void:
	current_health = maxi(0, current_health - maxi(0, amount))
	_update_health_bar()
	if current_health <= 0:
		queue_free()

func _apply_archetype() -> void:
	uses_projectiles = false
	match enemy_kind:
		"Rapido":
			max_health = 100
			move_speed = 155.0
			contact_damage = 12
			attack_distance = 44.0
			attack_cooldown_time = 0.85
			body_size = Vector2(32, 42)
			body_color = Color("#e5b84f")
		"Brutamontes":
			max_health = 320
			move_speed = 55.0
			contact_damage = 30
			attack_distance = 66.0
			attack_cooldown_time = 1.8
			body_size = Vector2(58, 68)
			body_color = Color("#7957a6")
		"Voador":
			max_health = 145
			move_speed = 105.0
			contact_damage = 16
			attack_distance = 62.0
			attack_cooldown_time = 1.25
			body_size = Vector2(46, 38)
			body_color = Color("#55b9c7")
		"Saltador":
			max_health = 165
			move_speed = 85.0
			contact_damage = 22
			attack_distance = 52.0
			attack_cooldown_time = 1.35
			body_size = Vector2(40, 48)
			body_color = Color("#83bd65")
		"Guardiao":
			max_health = 420
			move_speed = 42.0
			contact_damage = 36
			attack_distance = 70.0
			attack_cooldown_time = 2.0
			body_size = Vector2(64, 72)
			body_color = Color("#6484b8")
		"SlimeMusgoso":
			max_health = 30
			move_speed = 62.0
			contact_damage = 6
			attack_distance = 42.0
			attack_cooldown_time = 1.5
			body_size = Vector2(38, 30)
			body_color = Color("#72965a")
		"RastejanteMusgo":
			max_health = 20
			move_speed = 90.0
			contact_damage = 10
			attack_distance = 42.0
			attack_cooldown_time = 1.2
			body_size = Vector2(34, 28)
			body_color = Color("#6b8750")
		"GoblinBatedor":
			max_health = 45
			move_speed = 145.0
			contact_damage = 10
			attack_distance = 45.0
			attack_cooldown_time = 1.0
			body_size = Vector2(32, 46)
			body_color = Color("#8b9d54")
		"LoboCinzento":
			max_health = 55
			move_speed = 175.0
			contact_damage = 12
			attack_distance = 48.0
			attack_cooldown_time = 1.0
			body_size = Vector2(48, 30)
			body_color = Color("#87909b")
		"CogumeloEsporifero":
			max_health = 40
			move_speed = 45.0
			contact_damage = 8
			attack_distance = 260.0
			attack_cooldown_time = 2.0
			body_size = Vector2(40, 44)
			body_color = Color("#a36ab8")
			uses_projectiles = true
			projectile_speed = 230.0
			preferred_distance = 120.0
		"ArqueiroEspinhoSeco":
			max_health = 30
			move_speed = 72.0
			contact_damage = 15
			attack_distance = 300.0
			attack_cooldown_time = 1.7
			body_size = Vector2(34, 48)
			body_color = Color("#b68a55")
			uses_projectiles = true
			projectile_speed = 390.0
			preferred_distance = 180.0
		"VespaZumbidora":
			max_health = 15
			move_speed = 125.0
			contact_damage = 10
			attack_distance = 54.0
			attack_cooldown_time = 1.1
			body_size = Vector2(38, 28)
			body_color = Color("#d5b64d")
		"FlorCarnivora":
			max_health = 40
			move_speed = 0.0
			contact_damage = 12
			attack_distance = 260.0
			attack_cooldown_time = 1.8
			body_size = Vector2(54, 58)
			body_color = Color("#b34f67")
			uses_projectiles = true
			projectile_speed = 260.0
			preferred_distance = 0.0
		"GuardiaoTronco":
			max_health = 120
			move_speed = 38.0
			contact_damage = 20
			attack_distance = 76.0
			attack_cooldown_time = 2.0
			body_size = Vector2(66, 74)
			body_color = Color("#856344")
		_:
			max_health = 180
			move_speed = 95.0
			contact_damage = 18
			attack_distance = 58.0
			attack_cooldown_time = 1.4
			body_size = Vector2(42, 54)
			body_color = Color("#bd5264")

func _build_visual() -> void:
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = body_size
	collision.shape = shape
	add_child(collision)

	visual = Polygon2D.new()
	visual.name = "Visual"
	visual.polygon = PackedVector2Array([
		Vector2(-body_size.x / 2, -body_size.y / 2), Vector2(body_size.x / 2, -body_size.y / 2), Vector2(body_size.x / 2 + 4, body_size.y / 2 - 15),
		Vector2(body_size.x / 2 - 6, body_size.y / 2), Vector2(-body_size.x / 2 + 6, body_size.y / 2), Vector2(-body_size.x / 2 - 4, body_size.y / 2 - 15)
	])
	visual.color = body_color
	add_child(visual)
	if not campaign_display_name.is_empty():
		var name_label := Label.new()
		name_label.text = campaign_display_name
		name_label.position = Vector2(-65, -body_size.y / 2 - 36)
		name_label.size = Vector2(130, 20)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.add_theme_font_size_override("font_size", 11)
		add_child(name_label)

	var bar_back := ColorRect.new()
	bar_back.position = Vector2(-24, -body_size.y / 2 - 15)
	bar_back.size = Vector2(48, 6)
	bar_back.color = Color("#392b3c")
	add_child(bar_back)
	health_fill = ColorRect.new()
	health_fill.position = Vector2(-24, -body_size.y / 2 - 15)
	health_fill.size = Vector2(48, 6)
	health_fill.color = body_color
	add_child(health_fill)

func _update_health_bar() -> void:
	if health_fill:
		health_fill.size.x = 48.0 * float(current_health) / float(max_health)
