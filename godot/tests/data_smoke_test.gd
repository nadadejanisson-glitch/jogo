extends SceneTree

const RegionCatalog = preload("res://region_data.gd")
const WeaponSystem = preload("res://weapon_system.gd")
const RelicSystem = preload("res://run_relics.gd")

func _initialize() -> void:
	var failures: Array[String] = []
	for region_id in range(1, 12):
		var region: Dictionary = RegionCatalog.get_region(region_id)
		if str(region.get("name", "")).is_empty():
			failures.append("Região %d sem nome." % region_id)
		if RegionCatalog.get_platform_layout(region_id).is_empty():
			failures.append("Região %d sem plataformas." % region_id)
		if RegionCatalog.get_reward_options(region_id).size() != 2:
			failures.append("Região %d não possui duas recompensas." % region_id)
		for next_region in RegionCatalog.get_routes(region_id):
			if int(next_region) < 1 or int(next_region) > 11:
				failures.append("Rota inválida saindo da região %d." % region_id)

	for class_id in ["Mago", "Tank", "Equilibrado"]:
		var weapons: Array = WeaponSystem.get_class_weapons(class_id)
		if weapons.size() != 4:
			failures.append("Classe %s deveria ter quatro armas." % class_id)
		var rarities := {}
		for weapon_name in weapons:
			var weapon: Dictionary = WeaponSystem.get_weapon(str(weapon_name))
			rarities[str(weapon.get("rarity", ""))] = true
		if rarities.size() != 4:
			failures.append("Classe %s não cobre as quatro raridades." % class_id)

	if RelicSystem.get_bonus([]).get("hp", -1) != 0:
		failures.append("Bônus de relíquias vazio deveria ser zero.")

	if failures.is_empty():
		print("SMOKE TEST OK: 11 regiões, rotas, recompensas, 12 armas e relíquias.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)
