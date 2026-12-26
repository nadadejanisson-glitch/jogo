extends Area2D

@export_enum("Raizes", "Esporos", "Engrenagens", "Rajada", "Mare", "Brasa", "Gelo", "Espinhos", "Cristal", "FendaUmbral", "PulsoVazio") var trap_kind: String = "Raizes"
@export var damage: int = 14
@export var warning_time: float = 1.4
@export var active_time: float = 1.0
@export var inactive_time: float = 2.2

var cycle_time: float = 0.0
var is_active: bool = false
var visual: Polygon2D
var hit_cooldown: Dictionary = {}

const TRAP_COLORS := {
	"Raizes": [Color("#93613d"), Color("#d99a4e")],
	"Esporos": [Color("#704b88"), Color("#d77cff")],
	"Engrenagens": [Color("#626d78"), Color("#f0b64d")],
	"Rajada": [Color("#477b9c"), Color("#9deaff")],
	"Mare": [Color("#286d91"), Color("#5bd5e8")],
	"Brasa": [Color("#82452f"), Color("#ff713d")],
	"Gelo": [Color("#668fae"), Color("#c8f4ff")],
	"Espinhos": [Color("#536b43"), Color("#a9d65d")],
	"Cristal": [Color("#5e579a"), Color("#c6a5ff")],
	"FendaUmbral": [Color("#392b58"), Color("#b47aff")],
	"PulsoVazio": [Color("#34384c"), Color("#f0e2ff")]
}

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitoring = true
	body_entered.connect(_on_body_entered)
	var shape_node := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 38.0
	shape_node.shape = shape
	add_child(shape_node)
	visual = Polygon2D.new()
	visual.polygon = _shape_for_kind()
	add_child(visual)
	_update_state()

func _shape_for_kind() -> PackedVector2Array:
	match trap_kind:
		"Raizes":
			return PackedVector2Array([Vector2(-38,18), Vector2(-28,-2), Vector2(-14,12), Vector2(0,-20), Vector2(14,12), Vector2(28,-2), Vector2(38,18)])
		"Esporos":
			return PackedVector2Array([Vector2(-30,18), Vector2(-24,-12), Vector2(-8,-25), Vector2(0,-8), Vector2(10,-28), Vector2(25,-8), Vector2(30,18)])
		"Engrenagens":
			return _regular_polygon(12, 28.0, PI / 12.0)
		"Rajada":
			return PackedVector2Array([Vector2(-38,-8), Vector2(20,-8), Vector2(8,-22), Vector2(40,0), Vector2(8,22), Vector2(20,8), Vector2(-38,8)])
		"Mare":
			return PackedVector2Array([Vector2(-38,8), Vector2(-20,-8), Vector2(-5,8), Vector2(12,-12), Vector2(38,8), Vector2(30,20), Vector2(-30,20)])
		"Brasa":
			return PackedVector2Array([Vector2(-30,18), Vector2(-20,-5), Vector2(-8,8), Vector2(0,-28), Vector2(12,8), Vector2(22,-8), Vector2(32,18)])
		"Gelo":
			return PackedVector2Array([Vector2(-30,18), Vector2(-22,-10), Vector2(-10,18), Vector2(0,-28), Vector2(10,18), Vector2(22,-10), Vector2(30,18)])
		"Espinhos":
			return PackedVector2Array([Vector2(-34,18), Vector2(-24,-12), Vector2(-12,18), Vector2(0,-24), Vector2(12,18), Vector2(24,-12), Vector2(34,18)])
		"Cristal":
			return PackedVector2Array([Vector2(-30,18), Vector2(-18,-12), Vector2(-4,-28), Vector2(8,-8), Vector2(24,-20), Vector2(30,18)])
		"FendaUmbral":
			return PackedVector2Array([Vector2(-38,0), Vector2(-20,-18), Vector2(0,-8), Vector2(20,-20), Vector2(38,0), Vector2(18,18), Vector2(-18,18)])
		_:
			return _regular_polygon(8, 30.0, PI / 8.0)

func _regular_polygon(sides: int, radius: float, offset: float = 0.0) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in range(sides):
		var angle := TAU * float(i) / float(sides) + offset
		points.append(Vector2(cos(angle), sin(angle)) * radius)
	return points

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
	var colors: Array = TRAP_COLORS.get(trap_kind, TRAP_COLORS["Raizes"])
	visual.color = colors[1] if is_active else colors[0]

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
