extends RefCounted
## The three PDF arenas share one world, joined by two physical stair flights.
const Plan = preload("res://scripts/colonial_house.gd")
const NAME := "Full House - 3 Floors"
const LEVEL_HEIGHT := 3.6
const FLOOR_NAMES := ["BASEMENT", "FIRST FLOOR", "SECOND FLOOR"]
const STAIR_HOLE := Rect2(903,604,130,370)

static func floor_index(position: Vector3) -> int:
	return clampi(int(floor((position.y + .15) / LEVEL_HEIGHT)),0,2)

static func spawns() -> Array[Vector3]:
	var result: Array[Vector3] = []
	for level in range(3):
		var candidates := Plan.spawns(Plan.MAPS[level])
		for index in [0,2,4,6]:
			result.append(candidates[index] + Vector3.UP * level * LEVEL_HEIGHT)
	return result

static func build(g: Node3D) -> void:
	for level in range(3):
		var before := g.get_children()
		Plan.build(g, Plan.MAPS[level], true)
		for node in g.get_children():
			if node in before or not node is Node3D:
				continue
			node.position.y += level * LEVEL_HEIGHT
			node.set_meta("house_floor",level)
			node.add_to_group("house_floor_%d" % level)
			if node is FlushableToilet:
				node.toilet_id += level * 3
			if node.get_meta("floorplan_overlay",false):
				node.name = "FloorplanOverlay" if level == 0 else "FloorplanOverlay_%d" % level
		# Floor slabs stop bullets as well as grenades; ceiling pieces retain their layer.
	for level in range(2):
		build_stairs(g,level)

static func stair_point(level: int, fraction: float) -> Vector3:
	var z := lerpf(STAIR_HOLE.end.y,STAIR_HOLE.position.y,fraction)
	return Plan.point(STAIR_HOLE.get_center().x,z) + Vector3.UP * (level * LEVEL_HEIGHT + fraction * LEVEL_HEIGHT + .06)

static func build_stairs(g: Node3D, level: int) -> void:
	var start := stair_point(level,0) - Vector3.UP*.06
	var end := stair_point(level,1) - Vector3.UP*.06
	var half_width := STAIR_HOLE.size.x * Plan.SCALE * .5
	var ramp := StaticBody3D.new()
	ramp.name = "HouseStairs_%d" % level
	ramp.collision_layer = 1
	ramp.collision_mask = 0
	g.add_child(ramp)
	var vertices := PackedVector3Array()
	for x in [start.x-half_width,start.x+half_width]:
		vertices.append_array([Vector3(x,start.y-.15,start.z),Vector3(x,start.y,start.z),
			Vector3(x,end.y-.15,end.z),Vector3(x,end.y,end.z)])
	var shape := ConvexPolygonShape3D.new()
	shape.points = vertices
	var collision := CollisionShape3D.new()
	collision.shape = shape
	ramp.add_child(collision)
	var wood: StandardMaterial3D = g.ApartmentMaterials.surface("wood",Color("b99165"),.8)
	var runner: StandardMaterial3D = g.ApartmentMaterials.surface("fabric",Color("ad7471"),.98)
	var steps := 20
	var depth := (start.z-end.z)/steps
	for i in range(steps):
		var top := start.y+(i+1)*LEVEL_HEIGHT/steps
		var z := start.z-(i+.5)*depth
		g._create_box("StairTread",Vector3(start.x,top-.06,z),Vector3(half_width*2,.12,depth+.02),wood,false)
		g._create_box("StairRunner",Vector3(start.x,top+.006,z),Vector3(1.5,.016,depth+.02),runner,false)
		for side in [-1,1]:
			g._create_box("StairGuard",Vector3(start.x+side*(half_width-.04),top+.43,z),Vector3(.08,.9,depth+.02),g.white_material,true)
	var landing_names := ["UP TO FIRST FLOOR", "UP TO SECOND FLOOR"]
	g.ApartmentPolish.label(g,landing_names[level]+"\nWASD + SPACE TO JUMP",start+Vector3(0,2,.45),0,32,Color("ffe1a1"),.005)

static func rebuild_navigation(g: Node3D) -> void:
	g.navigation_pending = false
	g.nav_graph.clear()
	var step := .45
	for level in range(3):
		var cells: Dictionary = {}
		for x in range(int(Plan.SIZE.x/step)+1):
			for z in range(int(Plan.SIZE.y/step)+1):
				var p := Vector3(x*step+step*.5,level*LEVEL_HEIGHT+.05,z*step+step*.5)
				var source := Vector2(p.x,p.z)/Plan.SCALE+Plan.ORIGIN
				if STAIR_HOLE.grow(.3).has_point(source):
					continue
				if not g.get_world_3d().direct_space_state.intersect_shape(g._walk_query(p),1).is_empty():
					continue
				var support := PhysicsRayQueryParameters3D.create(p+Vector3.UP*.1,p-Vector3.UP*.25,1)
				if g.get_world_3d().direct_space_state.intersect_ray(support).is_empty():
					continue
				var id: int = g.nav_graph.get_point_count()
				g.nav_graph.add_point(id,p)
				cells[Vector2i(x,z)] = id
		for cell: Vector2i in cells:
			for offset in [Vector2i.RIGHT,Vector2i.DOWN]:
				if cells.has(cell+offset):
					var a: int = cells[cell]
					var b: int = cells[cell+offset]
					if g._can_walk(g.nav_graph.get_point_position(a),g.nav_graph.get_point_position(b)):
						g.nav_graph.connect_points(a,b)
	for level in range(2):
		var bottom := stair_point(level,0) + Vector3.BACK*.5
		var top := stair_point(level,1) + Vector3.FORWARD*.5
		var first: int = g.nav_graph.get_closest_point(bottom)
		var end: int = g.nav_graph.get_closest_point(top)
		var last := first
		for i in range(25):
			var p := stair_point(level,float(i)/24)
			var id: int = g.nav_graph.get_point_count()
			g.nav_graph.add_point(id,p)
			if g._can_walk(g.nav_graph.get_point_position(last),p):
				g.nav_graph.connect_points(last,id)
			last = id
		if g._can_walk(g.nav_graph.get_point_position(last),g.nav_graph.get_point_position(end)):
			g.nav_graph.connect_points(last,end)
