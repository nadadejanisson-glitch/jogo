extends Node

const SETTINGS_PATH := "user://settings.cfg"
const SAVE_PATH := "user://savegame.json"
const RegionCatalog = preload("res://region_data.gd")

var selected_class: String = "Mago"
var sound_enabled: bool = true
var language: String = "pt"
var hints_enabled: bool = true
var fullscreen_enabled: bool = true

var current_region_id: int = 1
var completed_regions: Array[int] = []
var route_history: Array[int] = []
var chosen_rewards: Dictionary = {}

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

func start_new_run() -> void:
	current_region_id = 1
	completed_regions.clear()
	route_history.clear()
	chosen_rewards.clear()
	save_game()

func get_available_routes() -> Array:
	return RegionCatalog.get_routes(current_region_id)

func complete_current_region(reward_name: String = "") -> void:
	if not completed_regions.has(current_region_id):
		completed_regions.append(current_region_id)
	if not reward_name.is_empty():
		chosen_rewards[str(current_region_id)] = reward_name
	save_game()

func choose_next_region(region_id: int) -> bool:
	if not get_available_routes().has(region_id):
		return false
	current_region_id = region_id
	route_history.append(region_id)
	save_game()
	return true

func save_game() -> bool:
	var data := {
		"selected_class": selected_class,
		"current_region_id": current_region_id,
		"completed_regions": completed_regions,
		"route_history": route_history,
		"chosen_rewards": chosen_rewards
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	return true

func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not parsed is Dictionary:
		return false
	selected_class = str(parsed.get("selected_class", "Mago"))
	if not selected_class in ["Mago", "Tank", "Equilibrado"]:
		selected_class = "Mago"
	current_region_id = clampi(int(parsed.get("current_region_id", 1)), 1, 11)
	completed_regions.clear()
	for value in parsed.get("completed_regions", []):
		var region_id := int(value)
		if region_id >= 1 and region_id <= 11 and not completed_regions.has(region_id):
			completed_regions.append(region_id)
	route_history.clear()
	for value in parsed.get("route_history", []):
		var region_id := int(value)
		if region_id >= 1 and region_id <= 11:
			route_history.append(region_id)
	var saved_rewards: Variant = parsed.get("chosen_rewards", {})
	chosen_rewards = saved_rewards.duplicate(true) if saved_rewards is Dictionary else {}
	return true
