extends Node

const SETTINGS_PATH := "user://settings.cfg"
const SAVE_PATH := "user://savegame.json"
const RegionCatalog = preload("res://region_data.gd")
const RelicSystem = preload("res://run_relics.gd")
const WeaponSystem = preload("res://weapon_system.gd")
signal run_gold_changed(value: int)
signal weapon_changed(weapon_name: String)

var selected_class: String = "Mago"
var sound_enabled: bool = true
var language: String = "pt"
var hints_enabled: bool = true
var fullscreen_enabled: bool = true

var current_region_id: int = 1
var campaign_completed: bool = false
var completed_regions: Array[int] = []
var route_history: Array[int] = []
var chosen_rewards: Dictionary = {}
var run_relics: Array[String] = []
var run_gold: int = 0
var current_weapon_name: String = ""
var memory_fragments: int = 0
var permanent_upgrades: Dictionary = {"vitalidade":0,"defesa":0,"mobilidade":0}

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
	_apply_display()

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

func set_fullscreen_enabled(enabled: bool) -> void:
	fullscreen_enabled = enabled
	_apply_display()
	save_settings()

func _apply_display() -> void:
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen_enabled else DisplayServer.WINDOW_MODE_WINDOWED
	DisplayServer.window_set_mode(mode)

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
	campaign_completed = false
	current_region_id = 1
	completed_regions.clear()
	route_history.clear()
	chosen_rewards.clear()
	run_relics.clear()
	run_gold = 0
	current_weapon_name = WeaponSystem.roll_weapon(selected_class, 1)
	save_game()

func get_available_routes() -> Array:
	return RegionCatalog.get_routes(current_region_id)

func complete_current_region(reward_name: String = "") -> void:
	if current_region_id == 11:
		campaign_completed = true
	if not completed_regions.has(current_region_id):
		completed_regions.append(current_region_id)
		memory_fragments += 1
	# A recompensa de relíquia é concedida em toda conclusão da região,
	# mesmo quando ela já foi concluída em uma campanha anterior.
	if not reward_name.is_empty():
		add_run_relic(reward_name)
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

func add_run_relic(relic_name: String) -> bool:
	if run_relics.has(relic_name):
		return false
	if run_relics.size() >= 6:
		run_relics.pop_front()
	run_relics.append(relic_name)
	save_game()
	return true

func try_weapon_drop() -> bool:
	if randf() > 0.035:
		return false
	var candidate := WeaponSystem.roll_weapon(selected_class, current_region_id)
	if candidate.is_empty() or WeaponSystem.get_rank(candidate) <= WeaponSystem.get_rank(current_weapon_name):
		return false
	current_weapon_name = candidate
	weapon_changed.emit(current_weapon_name)
	save_game()
	return true

func add_run_gold(amount: int) -> void:
	run_gold += maxi(0, amount)
	run_gold_changed.emit(run_gold)
	save_game()

func get_run_relic_bonus() -> Dictionary:
	return RelicSystem.get_bonus(run_relics)

func get_permanent_bonus() -> Dictionary:
	return {"hp":int(permanent_upgrades.get("vitalidade",0)) * 10,"defense":int(permanent_upgrades.get("defesa",0)),"speed":float(permanent_upgrades.get("mobilidade",0)) * 0.02}

func purchase_permanent_upgrade(upgrade_id: String) -> bool:
	if not permanent_upgrades.has(upgrade_id) or int(permanent_upgrades[upgrade_id]) >= 5 or memory_fragments < 2:
		return false
	memory_fragments -= 2
	permanent_upgrades[upgrade_id] = int(permanent_upgrades[upgrade_id]) + 1
	save_game()
	return true

func spend_run_gold(amount: int) -> bool:
	if amount <= 0 or run_gold < amount:
		return false
	run_gold -= amount
	run_gold_changed.emit(run_gold)
	save_game()
	return true

func save_game() -> bool:
	var data := {
		"selected_class": selected_class,
		"current_region_id": current_region_id,
		"campaign_completed": campaign_completed,
		"completed_regions": completed_regions,
		"route_history": route_history,
		"chosen_rewards": chosen_rewards,
		"run_relics": run_relics,
		"run_gold": run_gold,
		"current_weapon_name": current_weapon_name,
		"memory_fragments": memory_fragments,
		"permanent_upgrades": permanent_upgrades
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
	campaign_completed = bool(parsed.get("campaign_completed", false))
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
	run_relics.clear()
	for relic in parsed.get("run_relics", []):
		run_relics.append(str(relic))
	run_gold = maxi(0, int(parsed.get("run_gold", 0)))
	current_weapon_name = str(parsed.get("current_weapon_name", ""))
	if WeaponSystem.get_rank(current_weapon_name) < 0:
		current_weapon_name = WeaponSystem.roll_weapon(selected_class, current_region_id)
	memory_fragments = maxi(0, int(parsed.get("memory_fragments", 0)))
	var saved_upgrades: Variant = parsed.get("permanent_upgrades", {})
	if saved_upgrades is Dictionary:
		for upgrade_id in ["vitalidade","defesa","mobilidade"]:
			permanent_upgrades[upgrade_id] = clampi(int(saved_upgrades.get(upgrade_id, 0)), 0, 5)
	return true
