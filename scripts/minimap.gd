extends Control
## Uses the rendered floor's texture and bounds for exact marker alignment.
var game: Node3D
var refresh_time := 0.0
var map_rect := Rect2()
var world_bounds := Rect2()
var floor_texture: Texture2D
var active_floor := 0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	offset_left = 24
	offset_right = 284
	offset_top = -324
	offset_bottom = -92

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	refresh_time -= delta
	if refresh_time <= 0.0:
		refresh_time = 0.05
		refresh_map()
		queue_redraw()

func refresh_map() -> void:
	var overlay := game.get_node_or_null("FloorplanOverlay") as MeshInstance3D
	if game.selected_floor_plan == game.FullHouse.NAME:
		active_floor = game.FullHouse.floor_index(game.player.global_position) if is_instance_valid(game.player) else 1
		overlay = game.get_node_or_null("FloorplanOverlay" if active_floor == 0 else "FloorplanOverlay_%d" % active_floor) as MeshInstance3D
	if not overlay:
		floor_texture = null
		return
	var plane := overlay.mesh as PlaneMesh
	var material := overlay.material_override as StandardMaterial3D
	if not plane or not material:
		return
	floor_texture = material.albedo_texture
	world_bounds = Rect2(Vector2(overlay.position.x,overlay.position.z)-plane.size*.5,plane.size)
	var available := Vector2(size.x-24,size.y-82)
	var scale_factor := minf(available.x/plane.size.x,available.y/plane.size.y)
	var extent := plane.size*scale_factor
	map_rect = Rect2(Vector2((size.x-extent.x)*.5,34+(available.y-extent.y)*.5),extent)

func map_position(position: Vector3) -> Vector2:
	return map_rect.position+(Vector2(position.x,position.z)-world_bounds.position)/world_bounds.size*map_rect.size

func visible_combatants() -> Array[Node3D]:
	var result: Array[Node3D] = []
	for combatant in game.combatants:
		if is_instance_valid(combatant) and combatant.is_alive and (game.selected_floor_plan != game.FullHouse.NAME or game.FullHouse.floor_index(combatant.global_position) == active_floor):
			result.append(combatant)
	return result

func _draw() -> void:
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color(0.055,0.04,0.075,0.94)
	panel.border_color = Color("936083")
	panel.set_border_width_all(1)
	panel.set_corner_radius_all(10)
	draw_style_box(panel,Rect2(Vector2.ZERO,size))
	var font := ThemeDB.fallback_font
	var map_name: String = game.FullHouse.FLOOR_NAMES[active_floor] if game.selected_floor_plan == game.FullHouse.NAME else game.selected_floor_plan
	draw_string(font,Vector2(12,23),"MAP · "+map_name,HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("f5def0"))
	if not floor_texture:
		return
	draw_texture_rect(floor_texture,map_rect,false,Color(.8,.8,.85))
	if game.selected_floor_plan == "Photo House":
		var rooms: Dictionary = game.PhotoHouse.room_bounds()
		var names := {"office": "OFFICE", "stairs": "LATER", "kitchen": "KITCHEN", "hallway": "HALL", "tv_room": "TV / DINING", "bathroom": "BATH", "bedroom": "BEDROOM"}
		for key in rooms:
			var bounds: Rect2 = rooms[key]
			var center := bounds.get_center()
			var p := map_position(Vector3(center.x, 0, center.y))
			var extent := bounds.size.x / world_bounds.size.x * map_rect.size.x
			draw_string(font, p + Vector2(-extent*.5, 3), names[key], HORIZONTAL_ALIGNMENT_CENTER, extent, 7 if key == "stairs" else 9, Color("35352e"))
	elif game.selected_floor_plan == game.FullHouse.NAME or game.selected_floor_plan in game.ColonialHouse.MAPS:
		var level: int = active_floor if game.selected_floor_plan == game.FullHouse.NAME else game.ColonialHouse.MAPS.find(game.selected_floor_plan)
		for room in game.ColonialHouse.LABELS[level]:
			var p := map_position(game.ColonialHouse.point(room[1], room[2]))
			var label_width := font.get_string_size(room[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
			draw_string(font, p + Vector2(-label_width * .5, 3), room[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("35352e"))
	if not game.network_match_started:
		for toilet in game.get_toilets():
			if game.selected_floor_plan == game.FullHouse.NAME and game.FullHouse.floor_index(toilet.global_position) != active_floor:
				continue
			var p := map_position(toilet.global_position)
			var visited: bool = is_instance_valid(game.player) and game.player.has_flushed_toilet(toilet.toilet_id)
			var color := Color("80efa5") if visited else Color("ffdb76")
			draw_style_box(_toilet_marker(color), Rect2(p - Vector2(7, 9), Vector2(14, 18)))
			draw_string(font, p + Vector2(-4, 5), str(toilet.toilet_id), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("17121f"))
	var actors := visible_combatants()
	var allies := 0
	var opponents := 0
	for actor in actors:
		if actor == game.player:
			continue
		var ally: bool = game.are_teammates(game.player, actor)
		allies += int(ally)
		opponents += int(not ally)
		var p := map_position(actor.global_position)
		if map_rect.has_point(p):
			draw_circle(p,6,Color("17121f"))
			draw_circle(p,4,Color("78e6b6") if ally else Color("ff657e"))
	if is_instance_valid(game.player) and game.player.is_alive:
		var actor: Node3D = game.player
		var p := map_position(actor.global_position)
		var forward := -actor.global_basis.z
		var direction := Vector2(forward.x,forward.z).normalized()
		var side := Vector2(-direction.y,direction.x)
		var triangle := PackedVector2Array([p+direction*9,p-direction*5+side*5,p-direction*5-side*5])
		draw_circle(p,8,Color("17121f"))
		draw_colored_polygon(triangle,Color("68eeff"))
	draw_circle(Vector2(16,size.y-16),4,Color("68eeff"))
	draw_string(font,Vector2(27,size.y-11),"You",HORIZONTAL_ALIGNMENT_LEFT,-1,13)
	if game.network_coop:
		draw_circle(Vector2(80,size.y-16),4,Color("78e6b6"))
		draw_string(font,Vector2(91,size.y-11),"Allies · %d" % allies,HORIZONTAL_ALIGNMENT_LEFT,-1,13)
		draw_circle(Vector2(168,size.y-16),4,Color("ff657e"))
		draw_string(font,Vector2(179,size.y-11),"Bots · %d" % opponents,HORIZONTAL_ALIGNMENT_LEFT,-1,13)
	else:
		draw_circle(Vector2(87,size.y-16),4,Color("ff657e"))
		draw_string(font,Vector2(98,size.y-11),"Others · %d" % opponents,HORIZONTAL_ALIGNMENT_LEFT,-1,13)
	if not game.network_match_started:
		draw_string(font, Vector2(12, size.y-33), "Toilets: gold = loot · green = flushed", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("f7e1b9"))


func _toilet_marker(color: Color) -> StyleBoxFlat:
	var marker := StyleBoxFlat.new()
	marker.bg_color = color
	marker.border_color = Color("17121f")
	marker.set_border_width_all(2)
	marker.set_corner_radius_all(4)
	return marker
