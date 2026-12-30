extends Node2D
class_name ParallaxBackdrop

# Fundo procedural provisório. Os desenhos finais podem substituir estas formas
# sem alterar a lógica de paralaxe nem o Level Design.
var follow_target: Node2D
var region_id: int = 1
var far_layer: Node2D
var middle_layer: Node2D
var near_layer: Node2D
var _base_positions: Dictionary = {}

const RUINS_BACKGROUND: Texture2D = preload("res://assets/environment/fortaleza_ruinas_lunares.jpg")

const PALETTES := {
	1: [Color("#263d4b"), Color("#1c3540"), Color("#142b34")],
	2: [Color("#344b4a"), Color("#263e3d"), Color("#1b302f")],
	3: [Color("#45434a"), Color("#34333b"), Color("#25252d")],
	4: [Color("#46536a"), Color("#35445b"), Color("#27364c")],
	5: [Color("#31505c"), Color("#25414e"), Color("#193440")],
	6: [Color("#59433e"), Color("#44332f"), Color("#302725")],
	7: [Color("#526171"), Color("#3b4d60"), Color("#293a4d")],
	8: [Color("#51465b"), Color("#3e354d"), Color("#2c293e")],
	9: [Color("#46556c"), Color("#34445e"), Color("#24344e")],
	10: [Color("#403b58"), Color("#302d49"), Color("#22233a")],
	11: [Color("#39334f"), Color("#2a2843"), Color("#1c1d34")]
}

func configure(target: Node2D, selected_region: int) -> void:
	follow_target = target
	region_id = clampi(selected_region, 1, 11)
	_build_layers()

func _build_layers() -> void:
	var palette: Array = PALETTES.get(region_id, PALETTES[1])
	if region_id == 1:
		var ruins := Sprite2D.new()
		ruins.name = "FortalezaRuinasLunares"
		ruins.texture = RUINS_BACKGROUND
		ruins.position = Vector2(640, 360)
		ruins.scale = Vector2(5.0, 5.0)
		ruins.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ruins.z_index = -2
		add_child(ruins)
	far_layer = Node2D.new()
	middle_layer = Node2D.new()
	near_layer = Node2D.new()
	add_child(far_layer)
	add_child(middle_layer)
	add_child(near_layer)
	if region_id != 1:
		_add_ridge(far_layer, palette[0], 0.12, 470.0, 115.0, 0)
		_add_ridge(middle_layer, palette[1], 0.25, 555.0, 95.0, 1)
		_add_ridge(near_layer, palette[2], 0.42, 635.0, 70.0, 2)
	_base_positions[far_layer] = Vector2.ZERO
	_base_positions[middle_layer] = Vector2.ZERO
	_base_positions[near_layer] = Vector2.ZERO

func _add_ridge(layer: Node2D, tint: Color, factor: float, baseline: float, amplitude: float, seed_offset: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = region_id * 7919 + seed_offset * 101
	var points := PackedVector2Array([Vector2(-180, 760), Vector2(-180, baseline)])
	for x in range(-180, 1501, 150):
		var y := baseline - rng.randf_range(amplitude * 0.35, amplitude)
		points.append(Vector2(x, y))
	points.append(Vector2(1500, 760))
	points.append(Vector2(-180, 760))
	var shape := Polygon2D.new()
	shape.polygon = points
	shape.color = tint
	layer.add_child(shape)
	layer.set_meta("parallax_factor", factor)

func _process(_delta: float) -> void:
	if not is_instance_valid(follow_target):
		return
	# O ponto neutro é o centro da arena. Usar a posição absoluta do jogador
	# deslocava as camadas sempre para a esquerda e podia revelar vazios à direita.
	var camera_center_x := 640.0
	var relative_x := follow_target.global_position.x - camera_center_x
	for layer in [far_layer, middle_layer, near_layer]:
		if is_instance_valid(layer):
			var factor := float(layer.get_meta("parallax_factor", 0.0))
			layer.position.x = -relative_x * factor
