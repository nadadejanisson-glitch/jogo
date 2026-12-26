extends CharacterBody2D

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
	ability_name = str(data.get("ability_name"))
	ability_description = str(data.get("ability_description"))
	$Visual.color = data.get("primary_color")

func _physics_process(delta: float) -> void:
	var direction := Input.get_axis("move_left", "move_right")
	velocity.x = direction * speed
	if direction != 0.0:
		$Visual.scale.x = -1.0 if direction < 0.0 else 1.0
	if is_on_floor() and Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity
	if not is_on_floor():
		velocity.y += gravity * delta
	move_and_slide()
