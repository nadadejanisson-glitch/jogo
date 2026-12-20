extends Control

const BG := Color("#071326")
const PANEL := Color("#101f38")
const GOLD := Color("#e4bd70")
const BLUE := Color("#3f9be8")

var round_number := 1
var team_energy := 60
var status_label: Label
var round_label: Label
var energy_label: Label

func _ready() -> void:
	_build_screen()

func _build_screen() -> void:
	var background := ColorRect.new()
	background.color = BG
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 36)
	margin.add_theme_constant_override("margin_right", 36)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	add_child(margin)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 18)
	margin.add_child(layout)

	var heading := Label.new()
	heading.text = "GUERREIRO DA ESPADA AZUL"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_color_override("font_color", GOLD)
	heading.add_theme_font_size_override("font_size", 34)
	layout.add_child(heading)

	var subtitle := Label.new()
	subtitle.text = "AVENTURA • EDIÇÃO ANDROID NATIVA • GODOT"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_color_override("font_color", Color("#9db4d2"))
	subtitle.add_theme_font_size_override("font_size", 15)
	layout.add_child(subtitle)

	var divider := HSeparator.new()
	layout.add_child(divider)

	var party_title := Label.new()
	party_title.text = "SEU GRUPO"
	party_title.add_theme_color_override("font_color", GOLD)
	party_title.add_theme_font_size_override("font_size", 22)
	layout.add_child(party_title)

	var party := HBoxContainer.new()
	party.add_theme_constant_override("separation", 14)
	party.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(party)
	_add_character_card(party, "KAEL", "O Portador da Lâmina Azul", 100, 100)
	_add_character_card(party, "PYRAXIS", "O Sábio das Chamas", 86, 100)
	_add_character_card(party, "BORIN", "O Escudo de Ferro", 120, 120)

	var info := PanelContainer.new()
	info.add_theme_stylebox_override("panel", _panel_style())
	layout.add_child(info)
	var info_row := HBoxContainer.new()
	info_row.add_theme_constant_override("separation", 24)
	info.add_child(info_row)

	round_label = _info_label("Turno: 1")
	energy_label = _info_label("Energia: 60")
	info_row.add_child(round_label)
	info_row.add_child(energy_label)

	status_label = Label.new()
	status_label.text = "A aventura está pronta. Escolha uma ação para continuar."
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.add_theme_color_override("font_color", Color("#e5eaf2"))
	status_label.add_theme_font_size_override("font_size", 18)
	layout.add_child(status_label)

	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 14)
	layout.add_child(actions)
	_add_action_button(actions, "EXPLORAR", _explore)
	_add_action_button(actions, "PROTEGER O GRUPO", _protect)
	_add_action_button(actions, "RECUPERAR ENERGIA", _recover)

	var footer := Label.new()
	footer.text = "PRÉ-VERSÃO GODOT 0.5.0 • PROJETO EM RECONSTRUÇÃO"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_color_override("font_color", Color("#7188a7"))
	footer.add_theme_font_size_override("font_size", 12)
	layout.add_child(footer)

func _add_character_card(parent: HBoxContainer, hero_name: String, role: String, hp: int, max_hp: int) -> void:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", _panel_style())
	parent.add_child(card)

	var content := VBoxContainer.new()
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_theme_constant_override("separation", 10)
	card.add_child(content)

	var name_label := Label.new()
	name_label.text = hero_name
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.add_theme_color_override("font_color", GOLD)
	name_label.add_theme_font_size_override("font_size", 23)
	content.add_child(name_label)

	var role_label := Label.new()
	role_label.text = role
	role_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	role_label.add_theme_color_override("font_color", Color("#b9c8dc"))
	role_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(role_label)

	var hp_label := Label.new()
	hp_label.text = "VIGOR  %d / %d" % [hp, max_hp]
	hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hp_label.add_theme_color_override("font_color", Color("#80d6a1"))
	content.add_child(hp_label)

func _info_label(value: String) -> Label:
	var label := Label.new()
	label.text = value
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_color", GOLD)
	label.add_theme_font_size_override("font_size", 18)
	return label

func _add_action_button(parent: HBoxContainer, caption: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(230, 58)
	button.add_theme_font_size_override("font_size", 17)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_stylebox_override("normal", _button_style(BLUE))
	button.add_theme_stylebox_override("hover", _button_style(Color("#65b6fa")))
	button.add_theme_stylebox_override("pressed", _button_style(Color("#2465a0")))
	button.pressed.connect(callback)
	parent.add_child(button)

func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = PANEL
	style.border_color = Color("#304968")
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 16
	style.content_margin_bottom = 16
	return style

func _button_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(10)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	return style

func _explore() -> void:
	round_number += 1
	team_energy = maxi(0, team_energy - 5)
	status_label.text = "Você avançou para uma nova área. O caminho continua à frente."
	_update_info()

func _protect() -> void:
	team_energy = mini(100, team_energy + 8)
	status_label.text = "O grupo se reorganizou e está mais preparado para seguir."
	_update_info()

func _recover() -> void:
	team_energy = mini(100, team_energy + 15)
	status_label.text = "O grupo descansou por um instante e recuperou energia."
	_update_info()

func _update_info() -> void:
	round_label.text = "Turno: %d" % round_number
	energy_label.text = "Energia: %d" % team_energy
