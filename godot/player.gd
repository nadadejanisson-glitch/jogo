extends CharacterBody2D

signal attack_performed(damage: int)
signal health_changed(current: int, maximum: int)
signal died
signal weapon_changed(weapon_name: String)

const PlayerProjectileScript = preload("res://player_projectile.gd")
const WeaponSystem = preload("res://weapon_system.gd")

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
var skill_cooldown: float = 0.0
var is_attacking: bool = false
var death_emitted: bool = false
var weapon_name: String = ""
var weapon_data: Dictionary = {}
var safe_spawn_position: Vector2 = Vector2(140.0, 590.0)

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

func apply_weapon(selected_weapon: String) -> void:
	weapon_name = selected_weapon
	weapon_data = WeaponSystem.get_weapon(weapon_name)
	if weapon_data.is_empty():
		weapon_name = WeaponSystem.roll_weapon(GameState.selected_class, GameState.current_region_id)
		weapon_data = WeaponSystem.get_weapon(weapon_name)
	if GameState.current_weapon_name != weapon_name:
		GameState.current_weapon_name = weapon_name
		GameState.save_game()
	weapon_changed.emit(weapon_name)

func _ready() -> void:
	# O jogador colide apenas com o cenário; inimigos não podem empurrá-lo nem ser empurrados.
	collision_layer = 4
	collision_mask = 1
	floor_snap_length = 8.0
	safe_spawn_position = global_position

func set_safe_spawn_position(position: Vector2) -> void:
	safe_spawn_position = position

func _physics_process(delta: float) -> void:
	if current_health <= 0:
		return
	# Recuperação de segurança caso uma colisão de cenário falhe: evita queda infinita.
	if global_position.y > 760.0:
		global_position = safe_spawn_position
		velocity = Vector2.ZERO
		reset_physics_interpolation()
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	skill_cooldown = maxf(0.0, skill_cooldown - delta)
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
	if Input.is_action_just_pressed("skill"):
		use_class_skill()
	move_and_slide()

func try_attack() -> void:
	if attack_cooldown > 0.0 or is_attacking:
		return
	var speed_multiplier := float(weapon_data.get("speed", 1.0))
	var damage := roundi(float(attack_power) * float(weapon_data.get("damage", 1.0)))
	attack_cooldown = attack_interval * speed_multiplier
	is_attacking = true
	attack_performed.emit(damage)
	_show_attack_effect()
	if bool(weapon_data.get("projectile", false)):
		_fire_weapon_projectiles(damage)
	else:
		_hit_nearby_enemies(damage)
	await get_tree().create_timer(0.12).timeout
	is_attacking = false

func use_class_skill() -> void:
	if skill_cooldown > 0.0 or is_attacking or current_health <= 0:
		return
	is_attacking = true
	match str(GameState.selected_class):
		"Mago":
			skill_cooldown = 7.0
			var damage := roundi(float(attack_power) * 1.8)
			for angle in [-0.16, 0.0, 0.16]:
				_spawn_skill_projectile(damage, 650.0, 600.0, angle)
		"Tank":
			skill_cooldown = 8.0
			await _hit_skill_area(roundi(float(attack_power) * 1.65), 210.0, 126.0)
		_:
			skill_cooldown = 6.0
			_spawn_skill_projectile(roundi(float(attack_power) * 1.5), 720.0, 440.0, 0.0)
	await get_tree().create_timer(0.28).timeout
	is_attacking = false

func _spawn_skill_projectile(damage: int, projectile_speed: float, projectile_range: float, angle: float) -> void:
	var projectile = PlayerProjectileScript.new()
	projectile.damage = damage
	projectile.speed = projectile_speed
	projectile.lifetime = projectile_range / projectile_speed
	projectile.direction = Vector2(facing_direction, 0.0).rotated(angle)
	get_tree().current_scene.add_child(projectile)
	projectile.global_position = global_position + Vector2(36.0 * facing_direction, -14.0)

func _hit_skill_area(damage: int, reach: float, height: float) -> void:
	var area := Area2D.new()
	area.collision_layer = 0
	area.collision_mask = 2
	area.position = Vector2(reach * 0.5 * facing_direction, -8.0)
	var hitbox := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(reach, height)
	hitbox.shape = rectangle
	area.add_child(hitbox)
	add_child(area)
	await get_tree().physics_frame
	for target in area.get_overlapping_bodies():
		if target.is_in_group("enemies") and target.has_method("take_damage"):
			target.take_damage(damage)
	area.queue_free()

func _show_attack_effect() -> void:
	var effect := Polygon2D.new()
	effect.name = "AttackEffect"
	effect.polygon = PackedVector2Array([
		Vector2(0, -15), Vector2(48, -8), Vector2(58, 0),
		Vector2(48, 8), Vector2(0, 15)
	])
	effect.position = Vector2(35.0 * facing_direction, -4.0)
	effect.scale.x = facing_direction
	effect.scale.y = clampf(float(weapon_data.get("range", 100.0)) / 110.0, 0.8, 1.6)
	effect.color = Color(0.75, 0.9, 1.0, 0.85)
	add_child(effect)
	var tween := create_tween()
	tween.tween_property(effect, "modulate:a", 0.0, 0.12)
	tween.tween_callback(effect.queue_free)

func _fire_weapon_projectiles(damage: int) -> void:
	var amount := int(weapon_data.get("count", 1))
	var spread := float(weapon_data.get("spread", 0.0))
	var projectile_range := float(weapon_data.get("range", 390.0))
	for index in range(amount):
		var offset := float(index) - float(amount - 1) / 2.0
		var projectile = PlayerProjectileScript.new()
		projectile.damage = damage
		projectile.speed = 520.0
		projectile.lifetime = projectile_range / projectile.speed
		projectile.direction = Vector2(facing_direction, 0.0).rotated(offset * spread)
		get_tree().current_scene.add_child(projectile)
		projectile.global_position = global_position + Vector2(34.0 * facing_direction, -12.0)

func _hit_nearby_enemies(damage: int) -> void:
	var attack_area := Area2D.new()
	attack_area.collision_layer = 0
	attack_area.collision_mask = 2
	var reach := float(weapon_data.get("range", 100.0))
	attack_area.position = Vector2(reach * 0.52 * facing_direction, -4.0)
	var hit_shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(reach, 62)
	hit_shape.shape = rectangle
	attack_area.add_child(hit_shape)
	add_child(attack_area)
	await get_tree().physics_frame
	for target in attack_area.get_overlapping_bodies():
		if target.is_in_group("enemies") and target.has_method("take_damage"):
			target.take_damage(damage)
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
