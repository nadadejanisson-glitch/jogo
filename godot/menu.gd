extends Control

var class_select: OptionButton
var settings_label: Label

const DARK := Color("#101d36")
const PANEL := Color("#1b2d4b")
const BLUE := Color("#5bc0ff")
const TEXT := Color("#e8f2ff")

func _ready() -> void:
	_build_menu()

func _build_menu() -> void:
	var background := ColorRect.new()
	background.color = DARK
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(520, 560)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = PANEL
	panel_style.set_corner_radius_all(22)
	panel_style.set_content_margin_all(34)
	panel.add_theme_stylebox_override("panel", panel_style)
	center.add_child(panel)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 18)
	panel.add_child(content)

	var title := Label.new()
	title.text = "GUERREIRO DA ESPADA AZUL"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", TEXT)
	content.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Escolha sua classe e prepare-se para a aventura"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 16)
	subtitle.add_theme_color_override("font_color", Color("#b5c9e3"))
	content.add_child(subtitle)

	var class_label := Label.new()
	class_label.text = "PERSONAGEM"
	class_label.add_theme_font_size_override("font_size", 16)
	class_label.add_theme_color_override("font_color", BLUE)
	content.add_child(class_label)

	class_select = OptionButton.new()
	class_select.custom_minimum_size = Vector2(0, 54)
	class_select.add_item("Mago")
	class_select.add_item("Tank")
	class_select.add_item("Equilibrado")
	class_select.select(0)
	content.add_child(class_select)

	var start_button := _make_button("INICIAR AVENTURA")
	start_button.pressed.connect(_on_start_pressed)
	content.add_child(start_button)

	var settings_button := _make_button("CONFIGURAÇÕES")
	settings_button.pressed.connect(_on_settings_pressed)
	content.add_child(settings_button)

	settings_label = Label.new()
	settings_label.text = "Tela cheia: ativada"
	settings_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	settings_label.add_theme_color_override("font_color", Color("#b5c9e3"))
	settings_label.visible = false
	content.add_child(settings_label)

	var exit_button := _make_button("SAIR")
	exit_button.pressed.connect(_on_exit_pressed)
	content.add_child(exit_button)

func _make_button(caption: String) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(0, 58)
	button.add_theme_font_size_override("font_size", 19)
	return button

func _on_start_pressed() -> void:
	GameState.selected_class = class_select.get_item_text(class_select.selected)
	get_tree().change_scene_to_file("res://Main.tscn")

func _on_settings_pressed() -> void:
	GameState.fullscreen_enabled = not GameState.fullscreen_enabled
	if GameState.fullscreen_enabled:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		settings_label.text = "Tela cheia: ativada"
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		settings_label.text = "Tela cheia: desativada"
	settings_label.visible = true

func _on_exit_pressed() -> void:
	get_tree().quit()
