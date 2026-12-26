extends CharacterBody2D
signal defeated

const ProjectileScript = preload("res://projectile.gd")

@export var boss_name: String = "Guardião"
@export var is_miniboss: bool = false
@export var max_health: int = 900
@export var contact_damage: int = 24
@export_range(1, 11) var region_id: int = 1

var current_health: int
var target: Node2D
var attack_timer := 1.8
var pattern_index := 0
var gravity := float(ProjectSettings.get_setting("physics/2d/default_gravity"))
var health_fill: ColorRect
var visual: Polygon2D
var defeated_once := false
var attack_in_progress := false

func _ready() -> void:
	current_health = max_health
	collision_layer = 2
	collision_mask = 1
	add_to_group("enemies")
	target = get_tree().get_first_node_in_group("player")
	_build_visual()

func _physics_process(delta: float) -> void:
	if defeated_once:
		return
	if not is_instance_valid(target):
		target = get_tree().get_first_node_in_group("player")
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity.y = 0.0
	if is_instance_valid(target):
		if attack_in_progress:
			velocity.x = 0.0
		else:
			var dx := target.global_position.x - global_position.x
			visual.scale.x = signf(dx) if dx != 0.0 else visual.scale.x
			velocity.x = clampf(dx, -1.0, 1.0) * (42.0 if is_miniboss else 28.0)
	attack_timer -= delta
	if attack_timer <= 0.0 and is_instance_valid(target) and not attack_in_progress:
		_do_attack()
		attack_timer = (2.0 if is_miniboss else 1.55) if current_health > max_health * 0.5 else (1.5 if is_miniboss else 1.15)
	move_and_slide()

func _do_attack() -> void:
	pattern_index += 1
	var aim := (target.global_position - global_position).normalized()
	if not is_miniboss and region_id == 1:
		_root_stomp_attack()
		return
	if not is_miniboss and region_id == 2:
		_spore_swarm_attack(aim)
		return
	if is_miniboss:
		_do_regional_miniboss_pattern(aim)
		return
	_do_regional_boss_pattern(aim)

func _root_stomp_attack() -> void:
	attack_in_progress = true
	velocity.x = 0.0
	global_position.x = 640.0
	velocity.y = -650.0
	await get_tree().create_timer(0.45).timeout
	while is_instance_valid(self) and not is_on_floor():
		await get_tree().physics_frame
	if not is_instance_valid(self) or defeated_once:
		return
	# Duas ondas rasteiras saem do impacto em sentidos opostos.
	for direction in [Vector2.LEFT, Vector2.RIGHT]:
		_fire(direction, 360.0, contact_damage)
	attack_timer = 1.2
	attack_in_progress = false

func _spore_swarm_attack(aim: Vector2) -> void:
	attack_in_progress = true
	velocity.x = 0.0
	global_position.x = 640.0
	# A pausa de dois segundos dá ao jogador tempo para ler o ataque.
	await get_tree().create_timer(2.0).timeout
	if not is_instance_valid(self) or defeated_once or not is_instance_valid(target):
		return
	for angle in [-0.55, -0.25, 0.0, 0.25, 0.55]:
		_fire(aim.rotated(angle), 175.0, contact_damage, 0.32)
	attack_timer = 2.0
	attack_in_progress = false

func _do_regional_miniboss_pattern(aim: Vector2) -> void:
	match region_id:
		1, 8:
			_fire(aim.rotated(-0.2), 270.0, contact_damage)
			_fire(aim.rotated(0.2), 270.0, contact_damage)
		2, 9:
			_fire(aim, 210.0, contact_damage)
			_fire(aim.rotated(0.45), 210.0, contact_damage)
			_fire(aim.rotated(-0.45), 210.0, contact_damage)
		3, 6, 10:
			_fire(Vector2(signf(aim.x), -0.25), 340.0, contact_damage)
		4, 7:
			_fire(aim.rotated(-0.55), 240.0, contact_damage)
			_fire(aim.rotated(0.55), 240.0, contact_damage)
		5, 11:
			_fire(Vector2.LEFT, 300.0, contact_damage)
			_fire(Vector2.RIGHT, 300.0, contact_damage)

func _do_regional_boss_pattern(aim: Vector2) -> void:
	match region_id:
		1:
			# Ondas rasteiras alternadas.
			_fire(Vector2.LEFT, 340.0, contact_damage)
			_fire(Vector2.RIGHT, 340.0, contact_damage)
		2:
			# Nuvem de esporos: orbes lentos que corrigem a rota em direção ao jogador.
			for angle in [-0.55, -0.25, 0.0, 0.25, 0.55]:
				_fire(aim.rotated(angle), 175.0, contact_damage, 0.32)
		3:
			# Disparo em cruz.
			for direction in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
				_fire(direction, 285.0, contact_damage)
		4:
			# Rajada diagonal em leque.
			for angle in [-0.75, -0.4, 0.0, 0.4, 0.75]:
				_fire(aim.rotated(angle), 300.0, contact_damage)
		5:
			# Duas linhas horizontais e uma central.
			_fire(Vector2(-1, -0.18), 270.0, contact_damage)
			_fire(Vector2(-1, 0.18), 270.0, contact_damage)
			_fire(Vector2(1, 0), 270.0, contact_damage)
		6:
			# Rajada vertical que força reposicionamento.
			for angle in [-0.3, 0.0, 0.3]:
				_fire(Vector2.DOWN.rotated(angle), 315.0, contact_damage)
		7:
			# Leque amplo e lento.
			for angle in [-0.9, -0.6, -0.3, 0.0, 0.3, 0.6, 0.9]:
				_fire(aim.rotated(angle), 190.0, contact_damage)
		8:
			# Disparos em pares alternados.
			_fire(aim.rotated(-0.35), 320.0, contact_damage)
			_fire(aim.rotated(0.35), 320.0, contact_damage)
		9:
			# Cruz prismática rápida.
			for angle in [0.0, PI / 2.0, PI, PI * 1.5]:
				_fire(Vector2.RIGHT.rotated(angle), 380.0, contact_damage)
		10:
			# Leque de sombra com trajetórias convergentes.
			for angle in [-0.65, -0.3, 0.0, 0.3, 0.65]:
				_fire(aim.rotated(angle), 340.0, contact_damage)
		11:
			# Rajada final em oito direções.
			for i in range(8):
				var angle := TAU * float(i) / 8.0 + float(pattern_index % 2) * 0.2
				_fire(Vector2.RIGHT.rotated(angle), 310.0, contact_damage)

func abort_encounter() -> void:
	if defeated_once:
		return
	defeated_once = true
	defeated.emit()
	queue_free()

func _fire(direction: Vector2, projectile_speed: float, damage: int, homing_strength: float = 0.0) -> void:
	var projectile := ProjectileScript.new()
	projectile.direction = direction.normalized()
	projectile.speed = projectile_speed
	projectile.damage = damage
	projectile.homing_target = target if homing_strength > 0.0 else null
	projectile.homing_strength = homing_strength
	projectile.global_position = global_position + Vector2(0, -24)
	get_tree().current_scene.add_child(projectile)

func take_damage(amount: int) -> void:
	if defeated_once:
		return
	current_health = maxi(0, current_health - maxi(0, amount))
	if health_fill:
		health_fill.size.x = 180.0 * float(current_health) / float(max_health)
	if current_health <= 0:
		defeated_once = true
		defeated.emit()
		queue_free()

func _build_visual() -> void:
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(94, 104) if not is_miniboss else Vector2(72, 82)
	collision.shape = shape
	add_child(collision)
	visual = Polygon2D.new()
	visual.polygon = PackedVector2Array([Vector2(-48,-52),Vector2(38,-52),Vector2(58,-8),Vector2(38,52),Vector2(-42,52),Vector2(-58,-8)])
	visual.color = Color("#a65c42") if not is_miniboss else Color("#8c9a55")
	add_child(visual)
	var title := Label.new()
	title.text = boss_name
	title.position = Vector2(-100, -92)
	title.size = Vector2(200, 24)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 15)
	add_child(title)
	var bar_back := ColorRect.new()
	bar_back.position = Vector2(-90, -72)
	bar_back.size = Vector2(180, 9)
	bar_back.color = Color("#302633")
	add_child(bar_back)
	health_fill = ColorRect.new()
	health_fill.position = bar_back.position
	health_fill.size = bar_back.size
	health_fill.color = Color("#dc654e")
	add_child(health_fill)
