extends Node2D
class_name PreScenario

# Base visual procedural para as regiões da campanha.
# A geometria física continua separada em main.gd/LevelDesign.
const W := 1280.0
const H := 720.0
const REGION_TINTS := {
	1: Color("#ffffff"), 2: Color("#b7d9a0"), 3: Color("#d4a58c"),
	4: Color("#b9d4ee"), 5: Color("#9ed5e0"), 6: Color("#e4a17b"),
	7: Color("#c5d9f2"), 8: Color("#d6b9e8"), 9: Color("#a9c5ee"),
	10: Color("#b7a8e0"), 11: Color("#9f91d0")
}
var region_id: int = 1

func configure(selected_region: int) -> void:
	region_id = clampi(selected_region, 1, 11)
	modulate = REGION_TINTS.get(region_id, Color.WHITE)
	queue_redraw()

func _ready() -> void:
	z_index = -10
	z_as_relative = false
	queue_redraw()

func _draw() -> void:
	# Céu em degradê por faixas, para não depender de textura externa.
	# O céu e as serras distantes ficam a cargo do ParallaxBackdrop.
	# Não pintar um retângulo opaco aqui: isso esconderia as camadas de paralaxe.
	draw_circle(Vector2(1030, 145), 43, Color("#c4d5b6"))
	draw_circle(Vector2(1045, 133), 39, Color("#203b4b"))

	# Névoa translúcida sobre as serras de paralaxe.
	for i in range(5):
		var y := 390.0 + float(i) * 43.0
		draw_line(Vector2(0, y), Vector2(W, y + 18), Color(0.62, 0.82, 0.78, 0.045), 18.0)

	# Cachoeira ao fundo, atrás da área de jogo.
	draw_rect(Rect2(872, 385, 64, 175), Color("#477f87"))
	draw_rect(Rect2(884, 392, 12, 164), Color("#83c4c0"))
	draw_rect(Rect2(908, 402, 9, 151), Color("#6aa9ae"))
	draw_rect(Rect2(927, 415, 5, 136), Color("#9bd4c8"))
	draw_ellipse(Vector2(905, 565), Vector2(62, 10), Color(0.53, 0.78, 0.76, 0.45))

	# Árvores grandes nas bordas e copas em silhueta.
	_draw_tree(35, 625, 1.25, Color("#183b38"))
	_draw_tree(260, 615, 0.72, Color("#1d4840"))
	_draw_tree(650, 620, 0.88, Color("#1a413d"))
	_draw_tree(1195, 625, 1.18, Color("#173a36"))

	# Ruínas antigas: arcos, pilares quebrados e blocos de pedra.
	_draw_ruin(145, 590, 0.9)
	_draw_ruin(1080, 600, 1.0)
	draw_rect(Rect2(480, 495, 24, 118), Color("#405b57"))
	draw_rect(Rect2(469, 486, 46, 13), Color("#71847a"))
	draw_rect(Rect2(760, 520, 21, 93), Color("#3b5652"))
	draw_rect(Rect2(750, 511, 42, 12), Color("#71847a"))

	# Vegetação baixa e pedras nas extremidades, mantendo o centro livre.
	_draw_bush(65, 636, 1.0)
	_draw_bush(210, 638, 0.7)
	_draw_bush(1010, 637, 0.8)
	_draw_bush(1210, 638, 1.1)
	for p in [Vector2(72, 560), Vector2(310, 520), Vector2(570, 580), Vector2(990, 575), Vector2(1160, 540)]:
		draw_circle(p, 3.0, Color("#b8f078"))
		draw_circle(p, 8.0, Color(0.65, 0.95, 0.40, 0.12))

func _poly(points: PackedVector2Array, tint: Color) -> void:
	draw_colored_polygon(points, tint)

func _draw_tree(x: float, base_y: float, scale: float, tint: Color) -> void:
	var trunk_w := 30.0 * scale
	var trunk_h := 245.0 * scale
	draw_rect(Rect2(x - trunk_w * 0.5, base_y - trunk_h, trunk_w, trunk_h), Color("#493f35"))
	draw_rect(Rect2(x - trunk_w * 0.15, base_y - trunk_h, trunk_w * 0.22, trunk_h), Color("#66523b"))
	for i in range(7):
		var ox := (float(i % 3) - 1.0) * 54.0 * scale
		var oy := -trunk_h - float(i / 3) * 32.0 * scale
		var r := (48.0 + float(i % 2) * 12.0) * scale
		draw_circle(Vector2(x + ox, base_y + oy), r, tint)
		draw_circle(Vector2(x + ox - r * 0.22, base_y + oy - r * 0.22), r * 0.52, tint.lightened(0.10))

func _draw_ruin(x: float, base_y: float, scale: float) -> void:
	var w := 82.0 * scale
	var h := 205.0 * scale
	var stone := Color("#526b64")
	var light := Color("#82958a")
	draw_rect(Rect2(x, base_y - h, 17.0 * scale, h), stone)
	draw_rect(Rect2(x + w - 17.0 * scale, base_y - h, 17.0 * scale, h), stone)
	draw_rect(Rect2(x - 8.0 * scale, base_y - h - 13.0 * scale, w + 16.0 * scale, 18.0 * scale), light)
	draw_rect(Rect2(x + 8.0 * scale, base_y - h + 22.0 * scale, 9.0 * scale, 4.0 * scale), Color("#b1c2a1"))
	draw_rect(Rect2(x + w - 19.0 * scale, base_y - h + 76.0 * scale, 11.0 * scale, 5.0 * scale), Color("#b1c2a1"))

func _draw_bush(x: float, y: float, scale: float) -> void:
	var green := Color("#28563d")
	for i in range(5):
		var r := (14.0 + float(i % 2) * 5.0) * scale
		draw_circle(Vector2(x + (float(i) - 2.0) * 15.0 * scale, y - r * 0.6), r, green)
	draw_line(Vector2(x - 34.0 * scale, y), Vector2(x + 35.0 * scale, y), Color("#82a95c"), 3.0)

func _draw_ellipse(center: Vector2, radii: Vector2, tint: Color) -> void:
	var points := PackedVector2Array()
	for i in range(32):
		var angle := TAU * float(i) / 32.0
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	draw_colored_polygon(points, tint)
