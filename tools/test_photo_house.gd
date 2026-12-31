extends RefCounted
## Exercise map integration, physical routes, flush rewards, respawns, and restart.
func run(game: Node3D) -> void:
	game._load_floor_plan("Photo House")
	game.selected_player_lives = 3
	game.selected_lives = 3
	game._start_round()
	var tree := game.get_tree()
	for actor in game.combatants:
		actor.set_physics_process(false)
		actor.collision_layer = 0
	for i in range(6):
		await tree.physics_frame
	assert(not game.navigation_pending)
	assert(game.floor_selector.get_item_text(game.floor_selector.selected) == "Photo House")
	assert(game.get_toilets().size() == 3)
	assert(tree.get_nodes_in_group("sittable_chairs").size() == 4)
	game.minimap.refresh_map()
	assert(game.minimap.floor_texture != null)
	var rooms: Dictionary = game.PhotoHouse.room_bounds()
	assert(rooms.office.end.x == rooms.stairs.position.x and rooms.stairs.end.x == rooms.kitchen.position.x)
	assert(rooms.kitchen.end.x == rooms.hallway.position.x and rooms.hallway.end.x == rooms.bedroom.position.x)
	assert(rooms.tv_room.position.y == rooms.office.end.y and rooms.tv_room.end.x == rooms.kitchen.end.x)
	assert(rooms.bathroom.position.y == rooms.hallway.end.y and rooms.bathroom.position.x == rooms.tv_room.end.x)
	assert(rooms.bedroom.position.y == 0 and rooms.bedroom.end.y == rooms.bathroom.end.y)
	# Check actual partitions as well as the intended room relationships.
	for edge in [[Vector3(7,1.2,4),Vector3(9,1.2,4)],
		[Vector3(10,1.2,4),Vector3(12,1.2,4)],
		[Vector3(18,1.2,12),Vector3(20,1.2,12)],
		[Vector3(20,1.2,7),Vector3(20,1.2,9)],
		[Vector3(25,1.2,11),Vector3(27,1.2,11)]]:
		var ray := PhysicsRayQueryParameters3D.create(edge[0],edge[1],1)
		assert(not game.get_world_3d().direct_space_state.intersect_ray(ray).is_empty(),"Missing room partition")
	var start: Vector3 = game.PhotoHouse.spawns()[0]
	assert(game.find_apartment_path(start,Vector3(9.5,.05,4)).is_empty(),"Future stairs must stay reserved")
	assert(game.get_node_or_null("KitchenExteriorDoor") == null,"The marked kitchen door is the stairs entrance")
	for door_name in game.PhotoHouse.boundary_doors():
		var door: Node3D = game.get_node(door_name)
		var expected: Vector3 = game.PhotoHouse.boundary_doors()[door_name]
		assert(door.position.is_equal_approx(expected),"Closed doors must match the red marks")
		var inside := expected + Vector3(0,.05,1 if door_name == "FutureStairsDoor" else -1)
		assert(game.get_world_3d().direct_space_state.intersect_shape(game._walk_query(inside),1).is_empty(),"Furniture blocks a closed door")
		assert(not game.find_apartment_path(start,inside).is_empty(),"Cannot reach closed door")
		var outside := expected + Vector3(0,.05,-1 if door_name == "FutureStairsDoor" else 1)
		assert(not game._can_walk(inside,outside),"Closed doors must enclose the level")
	assert(game.get_node_or_null("PurpleWindowCurtain") != null)
	assert(game.get_node_or_null("PurpleDoorCurtain") == null)
	for p: Vector3 in game._coop_spawn_positions("Photo House") + game.PhotoHouse.doorways():
		assert(game.get_world_3d().direct_space_state.intersect_shape(game._walk_query(p),1).is_empty(),"Blocked spawn or doorway: %s" % p)
		assert(game.minimap.map_rect.has_point(game.minimap.map_position(p)))
		var route: PackedVector3Array = game.find_apartment_path(start,p)
		assert(not route.is_empty(),"Disconnected room: %s" % p)
		for index in range(1,route.size()):
			assert(game._can_walk(route[index-1],route[index]),"Route crosses furniture or wall")
	var bot: Node3D = game.combatants[1]
	bot.position = start
	for count in range(3):
		bot._choose_toilet_objective()
		assert(is_instance_valid(bot.toilet_target),"Every toilet must have a reachable approach")
		var toilet: Node3D = bot.toilet_target
		var route: PackedVector3Array = game.find_apartment_path(bot.position,bot.destination)
		assert(not route.is_empty() and route[-1].distance_to(bot.destination) < .4)
		bot.position = bot.destination
		game.player.position = bot.destination
		await tree.physics_frame
		assert(bot._can_flush_toilet(toilet),"Wall blocks toilet interaction")
		toilet.interact(bot)
		toilet.interact(game.player)
		assert(bot.flushed_toilets.size() == count+1)
		assert(game.player.flushed_toilets.size() == count+1)
		bot.toilet_target = null
	assert(bot.current_weapon == "rainbow_rifle" and game.player.current_weapon == "rainbow_rifle")
	game.player.respawn_at(start, 0.0)
	assert(game.player.health == 100 and game.player.flushed_toilets.size() == 3)
	game.pause_menu.open_pause()
	assert(tree.paused)
	game.pause_menu.resume()
	assert(not tree.paused)
	game._start_round()
	assert(game.selected_floor_plan == "Photo House" and game.combatants.size() == 4)
	assert(game.player.flushed_toilets.is_empty())
	game._show_main_menu()
	game._load_floor_plan("basment")
	game._load_floor_plan("Photo House")
	await tree.physics_frame
	assert(game.get_toilets().size() == 3 and tree.get_nodes_in_group("sittable_chairs").size() == 4)
	print("PHOTO_HOUSE_QA_OK spawns doors navigation toilets rewards respawn pause restart map cleanup")
	tree.quit()
