extends CharacterBody2D

@export var speed: float = 280.0
@export var jump_velocity: float = -560.0

var gravity: float = float(ProjectSettings.get_setting("physics/2d/default_gravity"))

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
