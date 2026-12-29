extends SceneTree

const RegionCatalog = preload("res://region_data.gd")
const LevelDesign = preload("res://level_design.gd")
const CampaignContent = preload("res://campaign_content.gd")
const WeaponSystem = preload("res://weapon_system.gd")
const RelicSystem = preload("res://run_relics.gd")
const CLASS_RESOURCES := {
	"Mago": "res://data/classes/mago.tres",
	"Tank": "res://data/classes/tank.tres",
	"Equilibrado": "res://data/classes/equilibrado.tres"
}
const EXPECTED_STATS := {
	"Mago": [135, 260.0, 65, 0.55, 15],
	"Tank": [270, 190.0, 105, 0.95, 50],
	"Equilibrado": [155, 320.0, 83, 0.28, 25]
}

func _initialize() -> void:
	var failures: Array[String] = []
	for region_id in range(1, 12):
		var region: Dictionary = RegionCatalog.get_region(region_id)
		if str(region.get("name", "")).is_empty():
			failures.append("Região %d sem nome." % region_id)
		if RegionCatalog.get_platform_layout(region_id).is_empty():
			failures.append("Região %d sem plataformas." % region_id)
		var stage: Dictionary = LevelDesign.get_stage(region_id)
		if stage.get("rooms", []).size() != 3 or stage.get("room_order", []).size() != 3:
			failures.append("Região %d não possui três salas conectadas." % region_id)
		for area in range(1, 4):
			var room: Dictionary = LevelDesign.get_room_definition(region_id, area)
			# Confere a rota de plataformas com a classe de menor salto.
			var route_platforms: Array = room.get("platforms", [])
			var jump_speed := 500.0
			var horizontal_speed := 190.0
			var gravity := float(ProjectSettings.get_setting("physics/2d/default_gravity"))
			var first_platform: Dictionary = route_platforms[0]
			var first_top := float(first_platform.position.y - first_platform.size.y * 0.5)
			var first_gap := maxf(0.0, float(first_platform.position.x - first_platform.size.x * 0.5) - 157.0)
			var first_rise := 640.0 - first_top
			var first_root := jump_speed * jump_speed - 2.0 * gravity * first_rise
			if first_root < 0.0:
				failures.append("Primeira plataforma da sala %d da região %d excede o salto do Tank." % [area, region_id])
			elif first_gap > horizontal_speed * (jump_speed + sqrt(first_root)) / gravity:
				failures.append("Primeira plataforma da sala %d da região %d está fora do alcance do Tank." % [area, region_id])
			for platform_index in range(route_platforms.size() - 1):
				var current: Dictionary = route_platforms[platform_index]
				var following: Dictionary = route_platforms[platform_index + 1]
				var gap := maxf(0.0, float(following.position.x - following.size.x * 0.5) - float(current.position.x + current.size.x * 0.5))
				var rise := maxf(0.0, float(current.position.y - current.size.y * 0.5) - float(following.position.y - following.size.y * 0.5))
				var discriminant := jump_speed * jump_speed - 2.0 * gravity * rise
				if discriminant < 0.0 or gap > horizontal_speed * (jump_speed + sqrt(maxf(0.0, discriminant))) / gravity:
					failures.append("Salto entre plataformas %d e %d impossível para Tank na sala %d da região %d." % [platform_index + 1, platform_index + 2, area, region_id])
			if room.get("platforms", []).size() < 3 or room.get("hazard_lanes", []).size() != 2:
				failures.append("Sala %d da região %d sem geometria ou faixas de perigo." % [area, region_id])
			if int(room.get("width", 0)) != 1280 or int(room.get("height", 0)) != 720:
				failures.append("Dimensões inválidas na sala %d da região %d." % [area, region_id])
		if str(stage.get("stage_id", "")).is_empty() or int(stage.get("region_id", 0)) != region_id:
			failures.append("Stage inválido na região %d." % region_id)
		if RegionCatalog.get_reward_options(region_id).size() != 2:
			failures.append("Região %d não possui duas recompensas." % region_id)
		var campaign_region: Dictionary = CampaignContent.get_region(region_id)
		if str(campaign_region.get("boss", "")).is_empty() or str(campaign_region.get("miniboss", "")).is_empty():
			failures.append("Região %d sem chefe ou miniboss definido." % region_id)
		for area_number in range(1, 4):
			if CampaignContent.get_area_enemies(region_id, area_number).size() < 3:
				failures.append("Região %d, área %d, sem variedade suficiente de inimigos." % [region_id, area_number])
		for next_region in RegionCatalog.get_routes(region_id):
			if int(next_region) < 1 or int(next_region) > 11:
				failures.append("Rota inválida saindo da região %d." % region_id)

	for class_id in ["Mago", "Tank", "Equilibrado"]:
		var class_data: Resource = load(CLASS_RESOURCES[class_id])
		var expected: Array = EXPECTED_STATS[class_id]
		var actual := [int(class_data.get("max_health")), float(class_data.get("move_speed")), int(class_data.get("attack_power")), float(class_data.get("attack_interval")), int(class_data.get("defense"))]
		if actual[0] != expected[0] or not is_equal_approx(actual[1], expected[1]) or actual[2] != expected[2] or not is_equal_approx(actual[3], expected[3]) or actual[4] != expected[4]:
			failures.append("Atributos-base da classe %s foram alterados." % class_id)
		var weapons: Array = WeaponSystem.get_class_weapons(class_id)
		if weapons.size() != 4:
			failures.append("Classe %s deveria ter quatro armas." % class_id)
		var rarities := {}
		for weapon_name in weapons:
			var weapon: Dictionary = WeaponSystem.get_weapon(str(weapon_name))
			rarities[str(weapon.get("rarity", ""))] = true
		if rarities.size() != 4:
			failures.append("Classe %s não cobre as quatro raridades." % class_id)

	for class_id in ["Mago", "Tank", "Equilibrado"]:
		if CampaignContent.get_character_story(class_id, 11).is_empty() or CampaignContent.get_character_ending(class_id).is_empty():
			failures.append("História ou final ausente para a classe %s." % class_id)

	if RelicSystem.DATA.size() != 22:
		failures.append("O catálogo deveria conter 22 relíquias.")
	if RelicSystem.get_bonus([]).get("hp", -1) != 0:
		failures.append("Bônus de relíquias vazio deveria ser zero.")

	# Contrato de colisão: jogador na camada 4; projéteis, armadilhas e
	# coletas devem procurar a camada 4, enquanto o jogador detecta o chão (1).
	var player_probe = preload("res://player.gd").new()
	root.add_child(player_probe)
	if player_probe.collision_layer != 4 or player_probe.collision_mask != 1:
		failures.append("Máscaras de colisão do jogador inválidas.")
	player_probe.queue_free()
	var projectile_probe = preload("res://projectile.gd").new()
	root.add_child(projectile_probe)
	if projectile_probe.collision_mask != 4:
		failures.append("Projéteis inimigos não detectam a camada do jogador.")
	projectile_probe.queue_free()
	var trap_probe = preload("res://campaign_trap.gd").new()
	root.add_child(trap_probe)
	if trap_probe.collision_mask != 4:
		failures.append("Armadilhas não detectam a camada do jogador.")
	trap_probe.queue_free()
	var pickup_probe = preload("res://health_pickup.gd").new()
	root.add_child(pickup_probe)
	if pickup_probe.collision_mask != 4:
		failures.append("Coletas de vida não detectam a camada do jogador.")
	pickup_probe.queue_free()

	if failures.is_empty():
		print("SMOKE TEST OK: 11 regiões, salas, chefes, minibosses, inimigos, histórias, atributos, armas, relíquias e colisões do jogador.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)
