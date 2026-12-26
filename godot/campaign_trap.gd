extends Area2D

@export_enum("Espinhos", "Vapor") var trap_kind: String = "Espinhos"
@export var damage: int = 14
@export var warning_time: float = 1.4
@export var active_time: float = 1.0
@export var inactive_time: float = 2.2

var cycle_time: float = 0.0
var is_active: bool = false
var visual: Polygon2D
var hit_cooldown: Dictionary = {}

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	body_entered.connect(_on_body_entered)
	var shape_node := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 34.0
	shape_node.shape = shape
	add_child(shape_node)
	visual = Polygon2D.new()
	if trap_kind == "Vapor":
		visual.polygon = PackedVector2Array([Vector2(-28,18), Vector2(-20,-12), Vector2(-10,-26), Vector2(0,-8), Vector2(10,-28), Vector2(20,-10), Vector2(28,18)])
		visual.color = Color("#a85cdb")
	else:
		visual.polygon = PackedVector2Array([Vector2(-30,18), Vector2(-22,-5), Vector2(-12,18), Vector2(-2,-12), Vector2(8,18), Vector2(19,-5), Vector2(30,18)])
		visual.color = Color("#9b9b9b")
	add_child(visual)
	_update_state()

func _process(delta: float) -> void:
	cycle_time += delta
	var cycle_length := warning_time + active_time + inactive_time
	var phase := fmod(cycle_time, cycle_length)
	var next_active := phase >= warning_time and phase < warning_time + active_time
	if next_active != is_active:
		is_active = next_active
		_update_state()
	if phase < warning_time:
		visual.modulate.a = 0.45 + 0.35 * absf(sin(cycle_time * 5.0))
	elif is_active:
		visual.modulate.a = 1.0
		for body in get_overlapping_bodies():
			_damage_player(body)
	else:
		visual.modulate.a = 0.28

func _update_state() -> void:
	if not is_instance_valid(visual):
		return
	if trap_kind == "Vapor":
		visual.color = Color("#d77cff") if is_active else Color("#704b88")
	else:
		visual.color = Color("#ff665c") if is_active else Color("#777f8b")

func _on_body_entered(body: Node2D) -> void:
	_damage_player(body)

func _damage_player(body: Node2D) -> void:
	if not is_active or not body.is_in_group("player") or not body.has_method("receive_damage"):
		return
	var id := body.get_instance_id()
	if hit_cooldown.has(id):
		return
	hit_cooldown[id] = true
	body.receive_damage(damage)
	get_tree().create_timer(1.0).timeout.connect(func(): hit_cooldown.erase(id))
