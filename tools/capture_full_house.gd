extends SceneTree
var game: Node3D

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._load_floor_plan(game.FullHouse.NAME)
	game.selected_player_health = 200
	game.selected_bot_health = 300
	game.player_health_selector.select(game.HEALTH_OPTIONS.find(200))
	game.bot_health_selector.select(game.HEALTH_OPTIONS.find(300))
	await capture("full_house_menu")
	game._start_round()
	for actor in game.combatants:
		actor.set_physics_process(false)
		if actor != game.player:
			actor.hide()
	game.banner_time = 0
	game.ui_banner.hide()
	game.spawn_controls_time = 0
	game.player.position = game.ColonialHouse.point(855,1075)+Vector3.UP*(game.FullHouse.LEVEL_HEIGHT+.05)
	game.player.look_at(game.FullHouse.stair_point(1,.45))
	await capture("full_house_stairs")
	game.player.position = game.ColonialHouse.point(520,910)+Vector3.UP*(game.FullHouse.LEVEL_HEIGHT+.05)
	game.player.look_at(game.ColonialHouse.point(520,740)+Vector3.UP*game.FullHouse.LEVEL_HEIGHT)
	await capture("full_house_music_partition")
	game.player.position = game.ColonialHouse.point(968,560)+Vector3.UP*(2*game.FullHouse.LEVEL_HEIGHT+.05)
	game.player.look_at(game.FullHouse.stair_point(1,.65))
	await capture("full_house_upstairs_stairwell")
	for level in range(3):
		game.player.position = game.FullHouse.spawns()[level*4]
		game.minimap.refresh_map()
		await capture("full_house_floor_%d" % level)
	# Inspect a real thrown/stuck poop grenade and the subsequent brown burst.
	game.player.position = game.ColonialHouse.point(1080,350)+Vector3.UP*.05
	game.player.rotation.y = -PI*.5
	game.throw_poop_grenade(game.player,game.player.camera.global_position,Vector3.RIGHT)
	var grenade: Node3D = game.get_node("PoopGrenade_%d" % game.grenade_serial)
	grenade.stick(game.player.position+Vector3(2,.7,0),Vector3.UP)
	await capture("full_house_sticky_poop")
	game.burst_poop_grenade(grenade)
	grenade.queue_free()
	await capture("full_house_brown_splash")
	game._show_main_menu()
	print("FULL_HOUSE_VISUALS_OK")
	quit()

func capture(name: String) -> void:
	for i in range(8):
		await process_frame
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://artifacts/"+name+".png") == OK)
