extends Node2D
class_name PreScenario

# Cenário provisório jogável: ruínas antigas, silhuetas ao fundo e piso físico.
# A arte final pode substituir este módulo sem alterar o personagem ou as fases.

const FLOOR_TOP := 640.0
const FLOOR_COLOR := Color("#4b5968")
const FLOOR_EDGE := Color("#91a7a8")

func _ready() -> void:
	_build_backdrop()
	_build_floor()
	_build_ruins()
	_build_ground_details()

func _poly(points: PackedVector2Array, color: Color, parent: Node2D = self) -> Polygon2D:
	var item := Polygon2D.new()
	item.polygon = points
	item.color = color
	parent.add_child(item)
	return item

func _rect(x: float, y: float, w: float, h: float, color: Color, parent: Node2D = self) -> Polygon2D:
	return _poly(PackedVector2Array([
		Vector2(x, y), Vector2(x + w, y),
		Vector2(x + w, y + h), Vector2(x, y + h)
	]), color, parent)

func _build_backdrop() -> void:
	# Lua, montanhas e névoa: formas simples para não depender de sprites.
	var moon := Polygon2D.new()
	var points := PackedVector2Array()
	for i in range(40):
		var a := TAU * float(i) / 40.0
		points.append(Vector2(cos(a) * 48.0, sin(a) * 48.0))
	moon.polygon = points
	moon.position = Vector2(1030, 145)
	moon.color = Color("#b8c5bd")
	add_child(moon)
	_poly(PackedVector2Array([
		Vector2(-30, 560), Vector2(170, 330), Vector2(330, 500),
		Vector2(520, 300), Vector2(760, 520), Vector2(960, 350),
		Vector2(1310, 555), Vector2(1310, 720), Vector2(-30, 720)
	]), Color("#253b48"))
	_poly(PackedVector2Array([
		Vector2(-20, 610), Vector2(210, 455), Vector2(390, 585),
		Vector2(610, 430), Vector2(820, 590), Vector2(1060, 455),
		Vector2(1300, 600), Vector2(1300, 720), Vector2(-20, 720)
	]), Color("#304b55"))
	# Faixas horizontais de névoa.
	_rect(0, 520, 1280, 3, Color(0.65, 0.78, 0.78, 0.10))
	_rect(0, 575, 1280, 2, Color(0.65, 0.78, 0.78, 0.08))

func _build_floor() -> void:
	var floor_body := StaticBody2D.new()
	floor_body.name = "PreScenarioFloor"
	floor_body.collision_layer = 1
	floor_body.collision_mask = 0
	floor_body.add_to_group("ground")
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(1320, 160)
	collision.shape = shape
	floor_body.add_child(collision)
	floor_body.position = Vector2(640, FLOOR_TOP + 80)
	add_child(floor_body)
	# Piso bem visível, com borda clara e blocos de pedra.
	_rect(-20, FLOOR_TOP, 1320, 80, FLOOR_COLOR)
	_rect(-20, FLOOR_TOP, 1320, 8, FLOOR_EDGE)
	for x in range(0, 1280, 128):
		_rect(float(x), FLOOR_TOP + 24, 2, 54, Color("#657482"))
		_rect(float(x + 18), FLOOR_TOP + 18, 62, 3, Color("#596a77"))

func _build_ruins() -> void:
	# Colunas quebradas e arco distante, sem invadir a área de movimento.
	_rect(70, 355, 34, 285, Color("#40515a"))
	_rect(58, 345, 58, 18, Color("#708087"))
	_rect(76, 405, 22, 12, Color("#89999a"))
	_rect(1170, 390, 34, 250, Color("#40515a"))
	_rect(1158, 380, 58, 18, Color("#708087"))
	_rect(1176, 455, 22, 12, Color("#89999a"))
	# Pilares quebrados ao longe.
	_rect(430, 430, 18, 125, Color("#354a54"))
	_rect(420, 420, 38, 12, Color("#62747a"))
	_rect(850, 455, 20, 100, Color("#354a54"))
	_rect(840, 445, 40, 12, Color("#62747a"))
	# Pequenas luzes azuis nas ruínas.
	for p in [Vector2(87, 470), Vector2(1187, 500), Vector2(438, 485), Vector2(860, 500)]:
		var glow := Polygon2D.new()
		glow.polygon = PackedVector2Array([Vector2(0,-7), Vector2(7,0), Vector2(0,7), Vector2(-7,0)])
		glow.position = p
		glow.color = Color("#72c8d0")
		add_child(glow)

func _build_ground_details() -> void:
	# Pedras e rachaduras decorativas sobre o piso.
	for i in range(14):
		var x := 28.0 + float(i) * 91.0
		_poly(PackedVector2Array([
			Vector2(x, 661), Vector2(x + 18, 657),
			Vector2(x + 34, 661), Vector2(x + 20, 665)
		]), Color("#293b48"))
	_rect(0, 718, 1280, 2, Color("#1b2934"))
