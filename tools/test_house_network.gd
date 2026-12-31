extends RefCounted
const MARKER := "res://artifacts/full_house_network_client_ok.txt"

func run(g: Node3D) -> void:
	var tree := g.get_tree()
	tree.create_timer(40).timeout.connect(func(): push_error("HOUSE_NETWORK_QA_TIMEOUT"); tree.quit(1))
	var host := "--qa-house-host" in OS.get_cmdline_user_args()
	g.player_name_edit.text = "House Host" if host else "House Guest"
	if host:
		g.selected_network_map = g.FullHouse.NAME
		g.selected_network_coop = true
		g.selected_network_lives = 3
		g.selected_player_health = 200
		g.selected_bot_health = 300
		g.selected_grenades = true
		g.host_port_edit.text = "27883"
		g.upnp_checkbox.set_pressed_no_signal(false)
		g._host_lobby()
		while g.lobby_players.size() < 2:
			await tree.process_frame
		g._start_network_match()
	else:
		g.join_ip_edit.text = "127.0.0.1"
		g.join_port_edit.text = "27883"
		g._join_lobby()
	while not g.network_match_started or not is_instance_valid(g.player):
		await tree.process_frame
	for actor in g.network_bots:
		actor.set_physics_process(false)
	assert(g.selected_floor_plan == g.FullHouse.NAME)
	assert(g.player.max_health == 200 and g.player.health == 200)
	assert(g.network_bots[0].max_health == 300)
	assert(g.player.grenade_count == 3 and g.player.poop_grenade_count == 3)
	if not host:
		g.player.input_enabled = false
		g.send_local_network_action("throw_poop_grenade")
		while g.player.poop_grenade_count != 2:
			await tree.process_frame
		assert(g.player.max_health == 200)
		var f := FileAccess.open(MARKER,FileAccess.WRITE)
		f.store_string("HOUSE_CLIENT_QA_OK health map grenade authoritative state")
		f.close()
		print("HOUSE_CLIENT_QA_OK")
		await tree.create_timer(.5).timeout
	else:
		while not FileAccess.file_exists(MARKER):
			await tree.process_frame
		var remote: Node
		for id in g.network_players:
			if id != 1:
				remote = g.network_players[id]
		assert(remote != null and remote.poop_grenade_count == 2)
		remote._tick_grenades(15)
		assert(remote.poop_grenade_count == 3 and remote.grenade_count == 4)
		remote.register_toilet_flush(1)
		assert(remote.poop_grenade_count == 6 and remote.grenade_count == 7)
		print("HOUSE_HOST_QA_OK network action health profiles refills flush")
	g._close_network_connection()
	tree.quit()
