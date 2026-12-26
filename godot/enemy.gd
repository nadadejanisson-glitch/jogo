extends CharacterBody2D

const ProjectileScript = preload("res://projectile.gd")
const HealthPickupScript = preload("res://health_pickup.gd")

@export_enum("Normal", "Rapido", "Brutamontes", "Voador", "Saltador", "Guardiao", "SlimeMusgoso", "GoblinBatedor", "LoboCinzento", "CogumeloEsporifero", "RastejanteMusgo", "ArqueiroEspinhoSeco", "VespaZumbidora", "FlorCarnivora", "GuardiaoTronco") var enemy_kind: String = "Normal"
@export var max_health: int = 180
@export var move_speed: float = 95.0
@export var contact_damage: int = 18
@export var attack_distance: float = 58.0
@export var attack_cooldown_time: float = 1.4
@export var campaign_display_name: String = ""
@export var campaign_region_id: int = 1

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
	_apply_campaign_profile()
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
	if current_health <= 0:
		return
	current_health = maxi(0, current_health - maxi(0, amount))
	_update_health_bar()
	if current_health <= 0:
		_drop_health_pickup()
		if randf() < 0.35:
			GameState.add_run_gold(randi_range(2, 5))
		GameState.try_weapon_drop()
		queue_free()

func _drop_health_pickup() -> void:
	# Nem todo inimigo deixa cura: chance pequena para manter o recurso valioso.
	if randf() > 0.18:
		return
	var pickup := HealthPickupScript.new()
	pickup.global_position = global_position + Vector2(0, -12)
	get_tree().current_scene.add_child(pickup)

# Perfis dos novos inimigos: derivados dos nove modelos-base da Floresta.
# Cada nome recebe papel, escala de atributos e, quando indicado, projétil básico.
const CAMPAIGN_PROFILES := {
	# Pântano
	"Sapo de Lodo": ["Saltador", 1.05], "Lesma Lamacenta": ["Brutamontes", 0.72], "Mosquito do Brejo": ["Voador", 0.72], "Lagarto Lodoso": ["Rapido", 0.92], "Aranha do Pântano": ["Normal", 1.05], "Caranguejo de Lodo": ["Brutamontes", 0.9], "Cogumelo Roxo": ["CogumeloEsporifero", 1.0], "Mariposa Esporífera": ["Voador", 0.9], "Devorador de Lodo": ["Guardiao", 0.85],
	# Minas
	"Rato de Mina": ["Rapido", 0.72], "Autômato Quebrado": ["Normal", 1.05], "Morcego de Minério": ["Voador", 0.9], "Escaravelho de Ferro": ["Brutamontes", 0.95], "Aranha de Engrenagem": ["Normal", 1.15], "Arqueiro Mecânico": ["ArqueiroEspinhoSeco", 1.1], "Broca Ambulante": ["Brutamontes", 1.15], "Sentinela Enferrujada": ["Guardiao", 1.0], "Golem de Sucata": ["Guardiao", 1.15],
	# Desfiladeiro
	"Cabra Rochosa": ["Rapido", 1.0], "Lagarto de Penhasco": ["Rapido", 1.05], "Aranha de Pedra": ["Normal", 1.0], "Harpia Cinzenta": ["Voador", 1.1], "Corvo das Alturas": ["Voador", 0.8], "Morcego do Abismo": ["Voador", 0.95], "Gárgula Rachada": ["Brutamontes", 1.0], "Planador do Vento": ["ArqueiroEspinhoSeco", 0.9], "Sentinela do Penhasco": ["Guardiao", 1.1],
	# Ruínas
	"Caranguejo de Coral": ["Brutamontes", 0.95], "Peixe-Lâmina": ["Rapido", 0.95], "Cavalo-Marinho Selvagem": ["Normal", 0.9], "Guerreiro Afogado": ["Normal", 1.2], "Enguia Abissal": ["Rapido", 1.1], "Polvo das Ruínas": ["CogumeloEsporifero", 1.1], "Água-Viva Azul": ["Voador", 1.0], "Concha Andante": ["Guardiao", 0.9], "Guardião Coralino": ["Brutamontes", 1.15],
	# Cidadela
	"Diabrete de Cinzas": ["Rapido", 0.8], "Soldado Carbonizado": ["Normal", 1.15], "Escorpião de Cinzas": ["Normal", 1.0], "Cão de Magma": ["Rapido", 1.2], "Morcego de Brasa": ["Voador", 0.95], "Golem Vulcânico": ["Guardiao", 1.2], "Arqueiro da Fornalha": ["ArqueiroEspinhoSeco", 1.15], "Máscara Incandescente": ["FlorCarnivora", 1.0], "Cavaleiro Carbonizado": ["Brutamontes", 1.2],
	# Tundra
	"Lobo da Neve": ["Rapido", 1.1], "Goblin Congelado": ["Normal", 0.95], "Aranha Cristalina": ["Normal", 1.0], "Esqueleto Glacial": ["Normal", 1.1], "Morcego de Gelo": ["Voador", 0.9], "Urso da Tundra": ["Guardiao", 1.2], "Arqueiro da Nevasca": ["ArqueiroEspinhoSeco", 1.0], "Espírito de Gelo": ["CogumeloEsporifero", 0.95], "Troll Congelado": ["Brutamontes", 1.25],
	# Jardim
	"Broto Espinhoso": ["Normal", 0.8], "Semente Saltadora": ["Saltador", 0.85], "Besouro de Rosas": ["Brutamontes", 0.9], "Aranha de Espinhos": ["Normal", 1.0], "Cipó Andante": ["Normal", 1.1], "Mariposa Violeta": ["Voador", 0.95], "Fada Crepuscular": ["ArqueiroEspinhoSeco", 0.8], "Flor Mordedora": ["FlorCarnivora", 1.1], "Trepadeira Colossal": ["Guardiao", 1.2],
	# Abismo
	"Aranha Prismática": ["Normal", 1.1], "Besouro de Cristal": ["Brutamontes", 0.95], "Lagarto Cristalino": ["Rapido", 1.05], "Morcego Prismático": ["Voador", 1.0], "Escorpião Prismático": ["Normal", 1.1], "Golem Fragmentado": ["Guardiao", 1.0], "Fragmento Flutuante": ["ArqueiroEspinhoSeco", 0.75], "Arqueiro de Quartzo": ["ArqueiroEspinhoSeco", 1.1], "Sentinela de Cristal": ["Brutamontes", 1.2],
	# Fortaleza
	"Soldado do Eclipse": ["Normal", 1.2], "Cão das Sombras": ["Rapido", 1.05], "Morcego Sombrio": ["Voador", 1.0], "Assassino Umbral": ["Rapido", 1.2], "Cavaleiro Caído": ["Brutamontes", 1.15], "Corvo Eclipse": ["Voador", 1.05], "Arqueiro Negro": ["ArqueiroEspinhoSeco", 1.2], "Espectro da Fortaleza": ["CogumeloEsporifero", 1.05], "Construto Umbral": ["Guardiao", 1.2],
	# Trono
	"Fragmento do Vazio": ["Normal", 0.9], "Aranha do Nada": ["Rapido", 1.05], "Inseto Dimensional": ["Rapido", 1.15], "Tentáculo Errante": ["Normal", 1.2], "Cavaleiro Desfeito": ["Brutamontes", 1.2], "Espectro Cósmico": ["Voador", 1.1], "Olho Errante": ["ArqueiroEspinhoSeco", 0.95], "Arqueiro Nulo": ["ArqueiroEspinhoSeco", 1.25], "Golem do Nada": ["Guardiao", 1.3]
}

func _apply_campaign_profile() -> void:
	if not CAMPAIGN_PROFILES.has(campaign_display_name):
		_apply_region_scaling()
		return
	var profile: Array = CAMPAIGN_PROFILES[campaign_display_name]
	enemy_kind = str(profile[0])
	var scale := float(profile[1])
	_apply_archetype()
	max_health = maxi(10, roundi(float(max_health) * scale))
	contact_damage = maxi(3, roundi(float(contact_damage) * scale))
	move_speed *= clampf(1.0 + (scale - 1.0) * 0.35, 0.75, 1.12)
	attack_cooldown_time = maxf(0.7, attack_cooldown_time / clampf(scale, 0.8, 1.2))
	_apply_region_scaling()

func _apply_region_scaling() -> void:
	var region_factor := 1.0 + float(maxi(0, campaign_region_id - 1)) * 0.055
	max_health = roundi(float(max_health) * region_factor)
	contact_damage = roundi(float(contact_damage) * (1.0 + float(maxi(0, campaign_region_id - 1)) * 0.035))
	move_speed *= 1.0 + float(maxi(0, campaign_region_id - 1)) * 0.008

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
