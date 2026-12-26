extends Control

const DARK := Color("#101d36")
const PANEL := Color("#1b2d4b")
const BLUE := Color("#5bc0ff")
const TEXT := Color("#e8f2ff")
const MUTED := Color("#b5c9e3")

var class_select: OptionButton
var continue_button: Button
var settings_panel: VBoxContainer
var sound_toggle: CheckButton
var fullscreen_toggle: CheckButton
var hints_toggle: CheckButton
var language_select: OptionButton
var settings_button: Button
var title_label: Label
var subtitle_label: Label
var class_label: Label
var start_button: Button
var exit_button: Button
var upgrades_button: Button
var upgrades_panel: VBoxContainer
var fragments_label: Label

func _ready() -> void:
	GameState.load_game()
	_build_menu()
	_refresh_continue_button()
	_refresh_language()

func _build_menu() -> void:
	var background := ColorRect.new()
	background.color = DARK
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(540, 620)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = PANEL
	panel_style.set_corner_radius_all(22)
	panel_style.set_content_margin_all(30)
	panel.add_theme_stylebox_override("panel", panel_style)
	center.add_child(panel)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	panel.add_child(content)

	title_label = Label.new()
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 28)
	title_label.add_theme_color_override("font_color", TEXT)
	content.add_child(title_label)

	subtitle_label = Label.new()
	subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle_label.add_theme_font_size_override("font_size", 16)
	subtitle_label.add_theme_color_override("font_color", MUTED)
	content.add_child(subtitle_label)

	class_label = Label.new()
	class_label.add_theme_font_size_override("font_size", 15)
	class_label.add_theme_color_override("font_color", BLUE)
	content.add_child(class_label)

	class_select = OptionButton.new()
	class_select.custom_minimum_size = Vector2(0, 48)
	class_select.add_item("Mago")
	class_select.add_item("Tank")
	class_select.add_item("Equilibrado")
	class_select.select(0)
	content.add_child(class_select)

	start_button = _make_button("")
	start_button.pressed.connect(_on_start_pressed)
	content.add_child(start_button)

	continue_button = _make_button("")
	continue_button.pressed.connect(_on_continue_pressed)
	content.add_child(continue_button)

	settings_button = _make_button("")
	settings_button.pressed.connect(_on_settings_pressed)
	content.add_child(settings_button)

	settings_panel = VBoxContainer.new()
	settings_panel.add_theme_constant_override("separation", 6)
	settings_panel.visible = false
	content.add_child(settings_panel)

	var sound_row := HBoxContainer.new()
	var sound_label := Label.new()
	sound_label.text = "Som / Sound"
	sound_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sound_row.add_child(sound_label)
	sound_toggle = CheckButton.new()
	sound_toggle.button_pressed = GameState.sound_enabled
	sound_toggle.toggled.connect(_on_sound_toggled)
	sound_row.add_child(sound_toggle)
	settings_panel.add_child(sound_row)

	var fullscreen_row := HBoxContainer.new()
	var fullscreen_label := Label.new()
	fullscreen_label.text = "Tela cheia / Fullscreen"
	fullscreen_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fullscreen_row.add_child(fullscreen_label)
	fullscreen_toggle = CheckButton.new()
	fullscreen_toggle.button_pressed = GameState.fullscreen_enabled
	fullscreen_toggle.toggled.connect(_on_fullscreen_toggled)
	fullscreen_row.add_child(fullscreen_toggle)
	settings_panel.add_child(fullscreen_row)

	var language_row := HBoxContainer.new()
	var language_label := Label.new()
	language_label.text = "Idioma / Language"
	language_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	language_row.add_child(language_label)
	language_select = OptionButton.new()
	language_select.add_item("Português")
	language_select.add_item("English")
	language_select.select(0 if GameState.language == "pt" else 1)
	language_select.item_selected.connect(_on_language_selected)
	language_row.add_child(language_select)
	settings_panel.add_child(language_row)

	var hints_row := HBoxContainer.new()
	var hints_label := Label.new()
	hints_label.text = "Habilitar dicas / Enable hints"
	hints_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hints_row.add_child(hints_label)
	hints_toggle = CheckButton.new()
	hints_toggle.button_pressed = GameState.hints_enabled
	hints_toggle.toggled.connect(_on_hints_toggled)
	hints_row.add_child(hints_toggle)
	settings_panel.add_child(hints_row)

	upgrades_button = _make_button("")
	upgrades_button.pressed.connect(_on_upgrades_pressed)
	content.add_child(upgrades_button)

	upgrades_panel = VBoxContainer.new()
	upgrades_panel.visible = false
	upgrades_panel.add_theme_constant_override("separation", 6)
	content.add_child(upgrades_panel)
	fragments_label = Label.new()
	upgrades_panel.add_child(fragments_label)
	_add_upgrade_button("vitalidade", "Vitalidade: +10 vida máxima por nível")
	_add_upgrade_button("defesa", "Proteção: +1 defesa por nível")
	_add_upgrade_button("mobilidade", "Mobilidade: +2% velocidade por nível")

	exit_button = _make_button("")
	exit_button.pressed.connect(_on_exit_pressed)
	content.add_child(exit_button)

func _make_button(caption: String) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(0, 48)
	button.add_theme_font_size_override("font_size", 18)
	return button

func _refresh_continue_button() -> void:
	continue_button.visible = FileAccess.file_exists(GameState.SAVE_PATH) and not GameState.campaign_completed

func _refresh_language() -> void:
	var english := GameState.language == "en"
	title_label.text = "BLUE SWORD WARRIOR" if english else "GUERREIRO DA ESPADA AZUL"
	subtitle_label.text = "Your adventure starts here" if english else "Sua aventura começa aqui"
	class_label.text = "NEW ADVENTURE — CHOOSE YOUR CLASS" if english else "NOVA AVENTURA — ESCOLHA SUA CLASSE"
	start_button.text = "START ADVENTURE" if english else "INICIAR AVENTURA"
	continue_button.text = "CONTINUE ADVENTURE" if english else "CONTINUAR AVENTURA"
	settings_button.text = "SETTINGS" if english else "CONFIGURAÇÕES"
	exit_button.text = "EXIT" if english else "SAIR"
	upgrades_button.text = "PERMANENT UPGRADES" if english else "MELHORIAS PERMANENTES"

func _add_upgrade_button(upgrade_id: String, caption: String) -> void:
	var button := _make_button(caption)
	button.pressed.connect(_on_upgrade_purchased.bind(upgrade_id))
	upgrades_panel.add_child(button)

func _refresh_upgrades() -> void:
	fragments_label.text = "Fragmentos de Memória: %d — custo: 2 por nível" % GameState.memory_fragments

func _on_upgrades_pressed() -> void:
	upgrades_panel.visible = not upgrades_panel.visible
	_refresh_upgrades()

func _on_upgrade_purchased(upgrade_id: String) -> void:
	if GameState.purchase_permanent_upgrade(upgrade_id):
		_refresh_upgrades()

func _on_start_pressed() -> void:
	GameState.selected_class = class_select.get_item_text(class_select.selected)
	GameState.start_new_run()
	get_tree().change_scene_to_file("res://Main.tscn")

func _on_continue_pressed() -> void:
	if not GameState.load_game():
		_refresh_continue_button()
		return
	get_tree().change_scene_to_file("res://Main.tscn")

func _on_settings_pressed() -> void:
	settings_panel.visible = not settings_panel.visible

func _on_sound_toggled(enabled: bool) -> void:
	GameState.set_sound_enabled(enabled)

func _on_fullscreen_toggled(enabled: bool) -> void:
	GameState.set_fullscreen_enabled(enabled)

func _on_language_selected(index: int) -> void:
	GameState.language = "pt" if index == 0 else "en"
	GameState.save_settings()
	_refresh_language()

func _on_hints_toggled(enabled: bool) -> void:
	GameState.hints_enabled = enabled
	GameState.save_settings()

func _on_exit_pressed() -> void:
	get_tree().quit()
