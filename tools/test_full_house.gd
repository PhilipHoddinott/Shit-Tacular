extends RefCounted

func run(game: Node3D) -> void:
	var tree := game.get_tree()
	tree.create_timer(55).timeout.connect(func(): push_error("FULL_HOUSE_QA_TIMEOUT"); tree.quit(1))
	game._load_floor_plan(game.FullHouse.NAME)
	game.selected_player_health = 200
	game.selected_bot_health = 300
	game.selected_player_lives = 5
	game.selected_lives = 5
	game.selected_grenades = true
	game._start_round()
	for actor in game.combatants:
		actor.set_physics_process(false)
		actor.collision_layer = 0
	for i in range(6):
		await tree.physics_frame
	assert(not game.navigation_pending)
	assert(game.get_toilets().size() == 9)
	var ids := {}
	for toilet in game.get_toilets():
		ids[toilet.toilet_id] = true
	assert(ids.size() == 9,"Toilet identities must stay unique across floors")
	var origin: Vector3 = game.FullHouse.spawns()[0]
	for p in game.FullHouse.spawns():
		assert(game.get_world_3d().direct_space_state.intersect_shape(game._walk_query(p),1).is_empty(),"Blocked full-house spawn: %s" % p)
		assert(not game.find_apartment_path(origin,p).is_empty(),"Disconnected floor / room: %s" % p)
	for level in range(3):
		game.player.position = game.FullHouse.spawns()[level*4]
		game.minimap.refresh_map()
		assert(game.minimap.active_floor == level and game.minimap.floor_texture != null)
	print("FULL_HOUSE_MAP_OK floors navigation unique toilets minimap")
	var player: FpsPlayer = game.player
	assert(player.health == 200 and player.max_health == 200)
	assert(game.combatants[1].health == 300)
	assert(player.grenade_count == 3 and player.poop_grenade_count == 3)
	player._tick_grenades(14.9)
	assert(player.grenade_count == 3)
	player._tick_grenades(.2)
	assert(player.grenade_count == 4 and player.poop_grenade_count == 4)
	game.get_toilets()[0].interact(player)
	assert(player.grenade_count == 7 and player.poop_grenade_count == 7)
	game.get_toilets()[0].interact(player)
	assert(player.grenade_count == 7,"Flush animation must prevent duplicate rewards")
	game.pause_menu.open_pause()
	var clock := player.grenade_recharge_remaining
	for i in range(5):
		await tree.process_frame
	assert(player.grenade_recharge_remaining == clock)
	game.pause_menu.resume()
	player.health = 100
	player.regeneration.reset()
	player._tick_regeneration(100)
	assert(player.health == 200,"Regeneration must use configured maximum")
	player.respawn_at(origin,0)
	assert(player.health == 200 and player.grenade_count == 3 and player.poop_grenade_count == 3)
	print("FULL_HOUSE_RULES_OK health refill flush pause respawn")
	# Compare flat half-max damage, attachment, self immunity, and a solid-wall occluder.
	var bot: ApartmentBot = game.combatants[1]
	bot.position = Vector3(23,.05,5)
	bot.spawn_protection_remaining = 0
	bot.collision_layer = 2
	var grenade: Node3D = game.PoopGrenade.new()
	grenade.setup(game,901,Vector3(22,1,5),Vector3.ZERO,player)
	grenade.set_physics_process(false)
	grenade.stick(bot.position+Vector3.UP*.8,Vector3.UP,bot)
	bot.position.x += .2
	grenade._physics_process(.01)
	assert(absf(grenade.position.x-bot.position.x) < .01,"Sticky grenade must follow its target")
	game.burst_poop_grenade(grenade)
	assert(bot.health == 150,"Poop must deal 50% of the target maximum")
	assert(player.health == 200)
	grenade.queue_free()
	bot.health = 300
	bot.position = Vector3(24,.05,5)
	var wall: Node3D = game._create_box("GrenadeTestWall",Vector3(23.5,1,5),Vector3(.1,2,3),game.wall_material,true)
	await tree.physics_frame
	grenade = game.PoopGrenade.new()
	grenade.setup(game,902,Vector3(23,1,5),Vector3.ZERO,player)
	grenade.set_physics_process(false)
	game.burst_poop_grenade(grenade)
	assert(bot.health == 300,"Solid walls must stop grenade damage")
	grenade.queue_free()
	wall.queue_free()
	await tree.physics_frame
	bot.position = Vector3(23,.05,5)
	grenade = game.PoopGrenade.new()
	grenade.setup(game,903,Vector3(21.5,1,5),Vector3(11,1,0),player)
	for i in range(15):
		await tree.physics_frame
	assert(is_instance_valid(grenade) and grenade.stuck,"Swept projectile must stick on impact")
	for i in range(140):
		await tree.physics_frame
	assert(not is_instance_valid(grenade) and bot.health == 150,"Fuse must burst the stuck grenade and apply damage")
	bot.collision_layer = 0
	print("FULL_HOUSE_POOP_OK attachment half damage occlusion")
	# Drive the actual player controller up both flights, including Space jumps.
	for level in range(2):
		player.respawn_at(game.FullHouse.stair_point(level,0)+Vector3.BACK*.6,0)
		player.collision_layer = 2
		player.set_physics_process(true)
		for i in range(12):
			await tree.physics_frame
		Input.action_press("move_forward")
		var reached := false
		for frame in range(320):
			if frame in [20,70,120]:
				Input.action_press("jump")
			elif frame in [21,71,121]:
				Input.action_release("jump")
			await tree.physics_frame
			if player.position.y >= (level+1)*game.FullHouse.LEVEL_HEIGHT-.05 and player.position.z < game.FullHouse.stair_point(level,1).z-.15:
				reached = true
				break
		Input.action_release("move_forward")
		Input.action_release("jump")
		player.set_physics_process(false)
		assert(reached,"WASD + Space must climb stair flight %d; stopped at %s" % [level,player.position])
		print("FULL_HOUSE_STAIRS_OK ",level)
	var all_combatants: Array = game.combatants.duplicate()
	game.combatants.assign([bot])
	for level in range(2):
		bot.respawn_at(game.FullHouse.stair_point(level,0)+Vector3.BACK*.6,0)
		bot.memory_time = 30
		bot.behavior = "investigate"
		bot.destination = game.FullHouse.stair_point(level,1)+Vector3.FORWARD*.6
		bot.current_path = game.find_apartment_path(bot.position,bot.destination)
		bot.path_refresh = 0
		bot.set_physics_process(true)
		var reached := false
		for i in range(420):
			await tree.physics_frame
			if bot.position.y >= (level+1)*game.FullHouse.LEVEL_HEIGHT-.05 and bot.position.z < game.FullHouse.stair_point(level,1).z-.15:
				reached = true
				break
		bot.set_physics_process(false)
		assert(reached,"Bot must physically navigate stair flight %d; %s" % [level,bot.position])
		print("FULL_HOUSE_BOT_STAIRS_OK ",level)
	game.combatants.assign(all_combatants)
	game._start_round()
	assert(game.player.max_health == 200 and game.combatants[1].max_health == 300)
	print("FULL_HOUSE_QA_OK")
	tree.quit()
