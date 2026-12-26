extends Node

const SETTINGS_PATH := "user://settings.cfg"

var selected_class: String = "Mago"
var sound_enabled: bool = true
var language: String = "pt"
var hints_enabled: bool = true
var fullscreen_enabled: bool = true

func _ready() -> void:
	load_settings()

func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) == OK:
		sound_enabled = bool(config.get_value("settings", "sound_enabled", true))
		language = str(config.get_value("settings", "language", "pt"))
		hints_enabled = bool(config.get_value("settings", "hints_enabled", true))
		fullscreen_enabled = bool(config.get_value("settings", "fullscreen_enabled", true))
	_apply_sound()

func save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("settings", "sound_enabled", sound_enabled)
	config.set_value("settings", "language", language)
	config.set_value("settings", "hints_enabled", hints_enabled)
	config.set_value("settings", "fullscreen_enabled", fullscreen_enabled)
	config.save(SETTINGS_PATH)

func set_sound_enabled(enabled: bool) -> void:
	sound_enabled = enabled
	_apply_sound()
	save_settings()

func _apply_sound() -> void:
	if AudioServer.get_bus_count() > 0:
		AudioServer.set_bus_mute(0, not sound_enabled)

func get_class_color() -> Color:
	match selected_class:
		"Tank":
			return Color("#4c9c83")
		"Equilibrado":
			return Color("#d49b4b")
		_:
			return Color("#8c72df")
