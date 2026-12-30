extends CharacterBody2D

var move_speed := 250.0
var damage_multiplier := 1.0
var attack_rate := 0.72
var max_health := 100
var health := 100

func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	var shape_node := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 19
	shape_node.shape = shape
	add_child(shape_node)
	var body := Polygon2D.new()
	body.polygon = PackedVector2Array([Vector2(0,-24),Vector2(19,-7),Vector2(15,19),Vector2(-15,19),Vector2(-19,-7)])
	body.color = Color("#55b9ff")
	add_child(body)
	var core := Polygon2D.new()
	core.polygon = PackedVector2Array([Vector2(0,-12),Vector2(7,0),Vector2(0,10),Vector2(-7,0)])
	core.color = Color("#e7f5ff")
	add_child(core)

func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector("move_left","move_right","move_up","move_down")
	velocity = direction * move_speed
	move_and_slide()
