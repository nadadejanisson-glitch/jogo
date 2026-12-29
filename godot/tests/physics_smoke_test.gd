extends SceneTree

func _initialize() -> void:
	call_deferred("_run_physics_checks")

func _run_physics_checks() -> void:
	var packed := load("res://Main.tscn") as PackedScene
	if packed == null:
		push_error("FALHA: Main.tscn não carregou.")
		quit(1)
		return
	var game := packed.instantiate()
	root.add_child(game)
	for frame in range(45):
		await physics_frame
	var players := get_nodes_in_group("player")
	var grounds := get_nodes_in_group("ground")
	var walls := get_nodes_in_group("arena_boundary")
	if players.size() != 1:
		push_error("FALHA: esperado exatamente um jogador; encontrado %d." % players.size())
		quit(1)
		return
	var player := players[0] as CharacterBody2D
	var pickups := get_nodes_in_group("room_pickups")
	if pickups.is_empty():
		push_error("FALHA: nenhuma coleta de cristal/gema foi criada na sala.")
		quit(1)
		return
	for pickup in pickups:
		if not pickup is Area2D or (pickup as Area2D).collision_mask != 4:
			push_error("FALHA: coleta não detecta a camada de colisão do jogador.")
			quit(1)
			return
	if grounds.is_empty():
		push_error("FALHA: nenhuma plataforma física de chão foi criada.")
		quit(1)
		return
	# Verifica também a camada visual: o cenário não pode ser apenas colisão invisível.
	var scenery := game.get_node_or_null("PreScenario")
	if scenery == null or not scenery.visible:
		push_error("FALHA: camada visual PreScenario ausente ou invisível.")
		quit(1)
		return
	if scenery.z_index >= 0:
		push_error("FALHA: cenário deve ficar atrás das plataformas e do jogador.")
		quit(1)
		return
	var backdrop := game.get_node_or_null("ParallaxBackdrop")
	if backdrop == null or backdrop.get_child_count() < 3:
		push_error("FALHA: fundo não possui as três camadas de paralaxe.")
		quit(1)
		return
	if backdrop.z_index >= scenery.z_index:
		push_error("FALHA: paralaxe deve ficar atrás do cenário de primeiro plano.")
		quit(1)
		return
	# O deslocamento das camadas deve ser relativo ao centro da câmera,
	# mantendo os três fundos dentro da cobertura da arena nos dois extremos.
	player.global_position.x = 140.0
	backdrop._process(0.0)
	var near_left_offset: float = backdrop.near_layer.position.x
	player.global_position.x = 1140.0
	backdrop._process(0.0)
	var near_right_offset: float = backdrop.near_layer.position.x
	if not is_equal_approx(near_left_offset, 210.0) or not is_equal_approx(near_right_offset, -210.0):
		push_error("FALHA: paralaxe não está centralizada corretamente (%.1f / %.1f)." % [near_left_offset, near_right_offset])
		quit(1)
		return
	var floor_body: StaticBody2D = null
	for ground in grounds:
		if ground is StaticBody2D and (ground as StaticBody2D).position.y >= 640.0:
			floor_body = ground as StaticBody2D
			break
	if floor_body == null:
		push_error("FALHA: piso principal contínuo não encontrado.")
		quit(1)
		return
	if floor_body.get_node_or_null("StoneBody") == null or floor_body.get_node_or_null("GrassTop") == null:
		push_error("FALHA: piso sem corpo de pedra ou superfície de grama visível.")
		quit(1)
		return
	var imported_art := floor_body.get_node_or_null("ImportedArtTiles") as TileMapLayer
	if imported_art == null or imported_art.tile_set == null or imported_art.get_used_cells().is_empty():
		push_error("FALHA: tileset CC0 importado não foi aplicado ao piso.")
		quit(1)
		return
	var art_source := imported_art.tile_set.get_source(0) as TileSetAtlasSource
	if art_source == null or art_source.texture == null:
		push_error("FALHA: textura do tileset importado não foi carregada.")
		quit(1)
		return
	if walls.size() != 2:
		push_error("FALHA: esperado duas paredes físicas; encontradas %d." % walls.size())
		quit(1)
		return
	if (player.collision_mask & 1) == 0:
		push_error("FALHA: máscara do jogador não detecta o cenário.")
		quit(1)
		return
	if not player.is_on_floor():
		push_error("FALHA: personagem não está apoiado no piso após 45 frames.")
		quit(1)
		return
	# Testa controles reais do InputMap: andar, saltar e iniciar ataque.
	var safe_spawn: Vector2 = player.safe_spawn_position
	player.global_position = safe_spawn
	player.velocity = Vector2.ZERO
	for frame in range(3):
		await physics_frame
	var start_x := player.global_position.x
	Input.action_press("move_right")
	for frame in range(8):
		await physics_frame
	Input.action_release("move_right")
	if player.global_position.x <= start_x + 8.0:
		push_error("FALHA: comando de movimento não deslocou o jogador.")
		quit(1)
		return
	player.global_position = safe_spawn
	player.velocity = Vector2.ZERO
	for frame in range(3):
		await physics_frame
	Input.action_press("jump")
	await physics_frame
	Input.action_release("jump")
	await physics_frame
	if player.global_position.y >= safe_spawn.y - 8.0:
		push_error("FALHA: comando de salto não elevou o jogador.")
		quit(1)
		return
	for frame in range(50):
		await physics_frame
	player.global_position = safe_spawn
	player.velocity = Vector2.ZERO
	for frame in range(3):
		await physics_frame
	Input.action_press("attack")
	await physics_frame
	Input.action_release("attack")
	if player.attack_cooldown <= 0.0:
		push_error("FALHA: comando de ataque não iniciou o ciclo de ataque.")
		quit(1)
		return
	# Tenta iniciar o jogador atravessando a barreira esquerda; a física deve contê-lo.
	player.global_position = Vector2(8.0, 610.0)
	for frame in range(8):
		await physics_frame
	if player.global_position.x < 27.0:
		push_error("FALHA: personagem atravessou a parede esquerda (x=%.2f)." % player.global_position.x)
		quit(1)
		return
	# Verifica também a parede direita.
	player.global_position = Vector2(1272.0, 610.0)
	await physics_frame
	if player.global_position.x > 1253.0:
		push_error("FALHA: personagem atravessou a parede direita (x=%.2f)." % player.global_position.x)
		quit(1)
		return
	# Simula queda para fora da arena e verifica retorno ao ponto seguro da sala.
	var expected_spawn: Vector2 = player.safe_spawn_position
	player.global_position = Vector2(500.0, 950.0)
	await physics_frame
	if player.global_position.distance_to(expected_spawn) > 1.0:
		push_error("FALHA: recuperação de queda não retornou ao ponto seguro: %s." % player.global_position)
		quit(1)
		return
	print("OK: cenário visual, paralaxe, tileset CC0, cristais/gemas coletáveis, piso, colisões, movimento, salto, ataque, paredes e recuperação de queda validados.")
	quit(0)
