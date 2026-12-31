extends SceneTree
## Visual review captures for the photo-derived map. Does not save preferences.
var game: Node3D

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._load_floor_plan("Photo House")
	game._start_round()
	for actor in game.combatants:
		actor.set_physics_process(false)
		if actor != game.player:
			actor.hide()
	game.banner_time = 0
	game.ui_banner.hide()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	game.player.position = Vector3(8,.05,14.3)
	game.player.look_at(Vector3(3.5,0,10.35))
	await capture("photo_house_living")
	game.player.position = Vector3(16,.05,14)
	game.player.look_at(Vector3(13.8,0,11.8))
	await capture("photo_house_dining")
	game.player.position = Vector3(15.8,.05,6.5)
	game.player.look_at(Vector3(18,0,2))
	await capture("photo_house_kitchen")
	game.player.position = Vector3(1.8,.05,6.4)
	game.player.look_at(Vector3(5.6,0,1.4))
	await capture("photo_house_office")
	game.player.position = Vector3(22,.05,9.3)
	game.player.look_at(Vector3(22.5,0,14.5))
	await capture("photo_house_bath")
	game.player.position = Vector3(14.5,.05,13.1)
	game.player.look_at(Vector3(16.1,0,15.95))
	await capture("photo_house_tv_door")
	game.player.position = Vector3(15.6,.05,3.2)
	game.player.look_at(Vector3(17.3,0,.05))
	await capture("photo_house_kitchen_door")
	game.hud_root.hide()
	game.get_node("Ceiling").hide()
	game.player.hide()
	var camera := Camera3D.new()
	game.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 21
	camera.position = Vector3(17,30,8)
	camera.rotation_degrees = Vector3(-90,0,0)
	camera.current = true
	for key in game.PhotoHouse.room_bounds():
		var bounds: Rect2 = game.PhotoHouse.room_bounds()[key]
		var center := bounds.get_center()
		var label := Label3D.new()
		label.text = str(key).replace("_"," ").to_upper()
		if key == "stairs":
			label.text = "STAIRS\nLATER"
		label.position = Vector3(center.x,4,center.y)
		label.rotation_degrees.x = -90
		label.pixel_size = .012
		label.font_size = 40
		label.outline_size = 12
		label.outline_modulate = Color("302e29")
		game.add_child(label)
	await capture("photo_house_overhead")
	game.get_node("Ceiling").show()
	game._show_main_menu()
	await capture("photo_house_menu")
	print("PHOTO_HOUSE_CAPTURES_OK")
	quit()

func capture(name: String) -> void:
	for i in range(8):
		await process_frame
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://artifacts/"+name+".png") == OK)
