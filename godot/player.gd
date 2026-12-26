extends CharacterBody2D

signal attack_performed(damage: int)
signal health_changed(current: int, maximum: int)
signal died

@export var speed: float = 280.0
@export var jump_velocity: float = -560.0

var max_health: int = 100
var current_health: int = 100
var attack_power: int = 20
var attack_interval: float = 0.55
var defense: int = 0
var ability_name: String = ""
var ability_description: String = ""
var gravity: float = float(ProjectSettings.get_setting("physics/2d/default_gravity"))
var facing_direction: float = 1.0
var attack_cooldown: float = 0.0
var is_attacking: bool = false
var death_emitted: bool = false

func apply_character_data(data: Resource) -> void:
	if data == null:
		return
	speed = float(data.get("move_speed"))
	jump_velocity = float(data.get("jump_velocity"))
	max_health = int(data.get("max_health"))
	current_health = max_health
	attack_power = int(data.get("attack_power"))
	attack_interval = float(data.get("attack_interval"))
	defense = int(data.get("defense"))
	var relic_bonus: Dictionary = GameState.get_run_relic_bonus()
	var permanent_bonus: Dictionary = GameState.get_permanent_bonus()
	max_health += int(relic_bonus.get("hp", 0)) + int(permanent_bonus.get("hp", 0))
	defense += int(relic_bonus.get("defense", 0)) + int(permanent_bonus.get("defense", 0))
	speed *= 1.0 + float(relic_bonus.get("speed", 0.0)) + float(permanent_bonus.get("speed", 0.0))
	current_health = max_health
	ability_name = str(data.get("ability_name"))
	ability_description = str(data.get("ability_description"))
	$Visual.color = data.get("primary_color")
	health_changed.emit(current_health, max_health)

func _physics_process(delta: float) -> void:
	if current_health <= 0:
		return
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	var direction := Input.get_axis("move_left", "move_right")
	velocity.x = direction * speed
	if direction != 0.0:
		facing_direction = signf(direction)
		$Visual.scale.x = facing_direction
	if is_on_floor() and Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity
	if not is_on_floor():
		velocity.y += gravity * delta
	if Input.is_action_just_pressed("attack"):
		try_attack()
	move_and_slide()

func try_attack() -> void:
	if attack_cooldown > 0.0 or is_attacking:
		return
	attack_cooldown = attack_interval
	is_attacking = true
	attack_performed.emit(attack_power)
	_show_attack_effect()
	_hit_nearby_enemies()
	await get_tree().create_timer(0.12).timeout
	is_attacking = false

func _show_attack_effect() -> void:
	var effect := Polygon2D.new()
	effect.name = "AttackEffect"
	effect.polygon = PackedVector2Array([
		Vector2(0, -15), Vector2(48, -8), Vector2(58, 0),
		Vector2(48, 8), Vector2(0, 15)
	])
	effect.position = Vector2(35.0 * facing_direction, -4.0)
	effect.color = Color(0.75, 0.9, 1.0, 0.85)
	effect.scale.x = facing_direction
	add_child(effect)
	var tween := create_tween()
	tween.tween_property(effect, "modulate:a", 0.0, 0.12)
	tween.tween_callback(effect.queue_free)

func _hit_nearby_enemies() -> void:
	var attack_area := Area2D.new()
	attack_area.collision_layer = 0
	attack_area.collision_mask = 2
	attack_area.position = Vector2(48.0 * facing_direction, -4.0)
	var hit_shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(76, 54)
	hit_shape.shape = rectangle
	attack_area.add_child(hit_shape)
	add_child(attack_area)
	await get_tree().physics_frame
	for target in attack_area.get_overlapping_bodies():
		if target.is_in_group("enemies") and target.has_method("take_damage"):
			target.take_damage(attack_power)
	attack_area.queue_free()

func receive_damage(incoming_damage: int) -> void:
	if current_health <= 0:
		return
	var final_damage := maxi(1, incoming_damage - defense)
	current_health = maxi(0, current_health - final_damage)
	health_changed.emit(current_health, max_health)
	if current_health == 0 and not death_emitted:
		death_emitted = true
		set_physics_process(false)
		died.emit()

func heal(amount: int) -> void:
	if current_health <= 0 or amount <= 0:
		return
	var previous_health := current_health
	current_health = mini(max_health, current_health + amount)
	if current_health != previous_health:
		health_changed.emit(current_health, max_health)
