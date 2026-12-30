extends CharacterBody2D

var move_speed := 250.0
var damage_multiplier := 1.0
var attack_rate := 0.72
var max_health := 100
var health := 100
var defense := 0
var class_id := "Mago"
var weapon_name := "Foco Arcano"
var attack_timer := 0.0
var invulnerability := 0.0
var visual: Polygon2D

func configure_class(selected: String) -> void:
	class_id = selected
	match class_id:
		"Tank":
			max_health = 270
			health = max_health
			move_speed = 190.0
			defense = 50
			weapon_name = "Martelo de Pedra"
			attack_rate = 1.05
			visual_color(Color("#4c9c83"))
		"Equilibrado":
			max_health = 155
			health = max_health
			move_speed = 320.0
			defense = 25
			weapon_name = "Lâmina Curta"
			attack_rate = 0.68
			visual_color(Color("#d49b4b"))
		_:
			max_health = 135
			health = max_health
			move_speed = 260.0
			defense = 15
			weapon_name = "Foco Arcano"
			attack_rate = 0.72
			visual_color(Color("#8c72df"))

func visual_color(value: Color) -> void:
	if is_instance_valid(visual):
		visual.color = value

func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	var shape_node := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 19
	shape_node.shape = shape
	add_child(shape_node)
	visual = Polygon2D.new()
	visual.polygon = PackedVector2Array([Vector2(0,-24),Vector2(19,-7),Vector2(15,19),Vector2(-15,19),Vector2(-19,-7)])
	visual.color = Color("#8c72df")
	add_child(visual)
	var core := Polygon2D.new()
	core.polygon = PackedVector2Array([Vector2(0,-12),Vector2(7,0),Vector2(0,10),Vector2(-7,0)])
	core.color = Color("#e7f5ff")
	add_child(core)
	configure_class(str(GameState.selected_class))

func _physics_process(delta: float) -> void:
	invulnerability = maxf(0.0, invulnerability-delta)
	var direction := Input.get_vector("move_left","move_right","move_up","move_down")
	velocity = direction * move_speed
	move_and_slide()

func receive_damage(amount: int) -> void:
	if invulnerability > 0.0 or health <= 0:
		return
	health = maxi(0, health-maxi(1, amount-defense/10))
	invulnerability = 0.65
	if health <= 0:
		get_tree().call_deferred("reload_current_scene")
