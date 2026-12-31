extends RefCounted
## Traced in the coordinates of the 1700 px-wide PDF renders (sheets 2–4).
## Each sheet is a separate arena. Stair footprints are closed off.
const MAPS := ["Colonial House - Basement", "Colonial House - First Floor", "Colonial House - Second Floor"]
const ORIGIN := Vector2(200, 130)
const PLAN_SIZE := Vector2(1300, 1090)
const SCALE := 0.022
const SIZE := PLAN_SIZE * SCALE
const HEIGHT := 2.9

const BOUNDARIES := [
	[[230,159],[1470,159],[1470,1116],[230,1116]],
	[[230,159],[1470,159],[1470,1116],[1045,1116],[1045,1187],[655,1187],[655,1116],[230,1116]],
	[[230,159],[1470,159],[1470,1116],[1045,1116],[1045,1187],[655,1187],[655,1116],[230,1116]],
]
const PARTITIONS := [
	[[230,610,901,610],[617,610,617,882],
	 [230,882,357,882],[452,882,753,882],[848,882,901,882]],
	[[230,572,431,572],[431,572,431,630],[431,725,431,856],[230,856,431,856],
	 [431,809,668,809],[668,551,668,982],[668,1077,668,1116],
	 [668,551,784,551],[668,620,784,620],[784,551,784,573],[784,608,784,660],
	 [784,755,784,929],[668,867,784,867],[668,929,697,929],[755,929,784,929],
	 [1033,669,1470,669],[1033,668,1033,993],[1033,1087,1033,1116]],
	[[230,361,364,361],[364,159,364,282],[364,354,364,361],
	 [749,159,749,490],[1034,159,1034,490],
	 [230,490,475,490],[617,490,850,490],[945,490,1082,490],[1176,490,1197,490],
	 [419,490,419,554],[419,649,419,717],[230,717,419,717],
	 [773,490,773,518],[773,612,773,689],
	 [646,689,773,689],[646,689,646,748],[646,843,646,891],[646,891,773,891],
	 [773,891,773,643],[773,643,794,643],[889,643,903,643],
	 [702,891,702,1116],[1033,919,1033,1116],
	 [903,604,903,974],[1033,604,1033,919],
	 [1033,646,1082,646],[1176,646,1470,646],[1197,490,1197,646],
	 [1197,538,1271,538],[1370,538,1470,538],
	 [1233,646,1233,740],[1233,740,1297,740],[1392,740,1470,740]],
]
const STAIRS := [Rect2(901,604,127,365), Rect2(903,606,130,368), Rect2(903,604,130,315)]
const SPAWNS := [
	[[350,340],[760,340],[1160,325],[1340,660],[1240,1000],[760,1030],[410,736],[744,711],[385,1000],[550,510],[1170,770]],
	[[738,305],[1050,317],[1235,546],[368,362],[332,688],[508,925],[826,1010],[1195,860],[1265,1020],[884,801],[520,594]],
	[[887,524],[935,369],[1183,295],[1125,850],[821,981],[500,848],[510,550],[599,404],[334,600],[1360,971],[856,782]],
]
const TOILETS := [
	[[296,770,-PI*.5],[670,677,PI],[1374,923,PI*.5]],
	[[725,659,PI],[305,615,PI],[1386,1024,PI*.5]],
	[[302,219,PI],[978,219,PI],[638,400,0.0]],
]
const LABELS := [
	[["REC ROOM",834,368],["LAUNDRY",408,771],["MECHANICAL",752,771]],
	[["KITCHEN",441,312],["DINING",817,288],["LIVING",1230,342],
	 ["SIDE ENTRY",334,674],["BATH",725,753],["MUSIC ROOM",438,984],["TV ROOM",1234,851]],
	[["MAIN BATH",515,345],["BATH",922,327],["BEDROOM",1246,394],
	 ["HALL",1078,556],["MAIN BED",443,922],["OFFICE",848,1044],["BEDROOM",1230,914]],
]
const WINDOWS := [
	[[407,159,107,0],[585,159,106,0],[1115,159,106,0],[1293,159,107,0]],
	[[850,159,142,0],[1098,159,106,0],[1288,159,107,0],[230,341,162,1],
	 [230,986,107,1],[1470,832,107,-1],[443,1116,107,2],[1257,1116,107,2]],
	[[502,159,142,0],[916,159,70,0],[1195,159,140,0],[1470,339,106,-1],
	 [1470,936,106,-1],[337,1116,108,2],[549,1116,108,2],
	 [850,1187,142,2],[1155,1116,107,2],[1369,1116,106,2]],
]
const FURNITURE := [
	[["Washer",565,692,80,85,.96,"ivory"],["Dryer",565,796,80,85,.96,"ivory"],
	 ["Freezer",609,932,170,65,.97,"ivory"],["Boiler",841,749,75,79,1.45,"steel"],
	 ["WorkBench",416,235,240,70,1.05,"oak"],["Storage",1240,615,240,63,1.24,"steel"]],
	[["KitchenCounter",287,371,72,350,.94,"ivory"],["Range",462,203,103,74,.97,"steel"],
	 ["Fridge",632,209,103,87,1.87,"steel"],["Island",525,436,123,158,1.01,"oak"],
	 ["SecondSink",625,703,68,195,.92,"ivory"],["Cabinet",723,520,120,50,1.15,"oak"],
	 ["DiningTable",829,394,82,151,.76,"oak"],["Fireplace",1446,421,32,105,1.18,"steel"],
	 ["MediaCabinet",1427,919,61,122,.79,"blue"],["KeyboardStand",400,1065,111,34,.78,"steel"]],
	[["Tub",494,233,189,80,.66,"ivory"],["Shower",699,257,79,147,.14,"steel"],
	 ["Vanity",379,450,145,65,.87,"oak"],["BathTub",804,268,90,157,.67,"ivory"],
	 ["BathVanity",784,411,52,137,.88,"oak"],["Desk",857,1127,163,56,.78,"oak"],
	 ["Dresser",1305,205,155,84,.98,"oak"]],
]


static func point(x: float, z: float) -> Vector3:
	var p := (Vector2(x, z) - ORIGIN) * SCALE
	return Vector3(p.x, 0.0, p.y)


static func spawns(map_name: String) -> Array[Vector3]:
	var result: Array[Vector3] = []
	for p in SPAWNS[MAPS.find(map_name)]:
		result.append(point(p[0], p[1]) + Vector3.UP * .05)
	return result


static func build(game: Node3D, map_name: String, connected: bool = false) -> void:
	var floor_index := MAPS.find(map_name)
	var floor_finish: StandardMaterial3D = game.ApartmentMaterials.surface("wood", Color("cda879"), .78)
	if floor_index == 0:
		floor_finish = game._material(Color("a5a39b"), .9)
	var paint: StandardMaterial3D = game._material(Color("e3d8c8"), .93)
	var colors := {"ivory": game.white_material, "oak": game.wood_material,
		"steel": game.dark_material, "blue": game._material(Color("527585"), .72)}
	for bounds in [Rect2(230,159,1240,957), Rect2(655,1116,390,71)]:
		if bounds.position.y >= 1116 and floor_index == 0:
			break
		if connected and bounds.position.y < 1116:
			var hole := Rect2(903,604,130,370)
			for piece in cut_hole(bounds, hole) if floor_index > 0 else [bounds]:
				slab(game, "Floor", piece, -.08, .16, floor_finish, true)
			for piece in cut_hole(bounds, hole) if floor_index < 2 else [bounds]:
				slab(game, "Ceiling", piece, HEIGHT + .06, .12, game.white_material, false)
		else:
			slab(game, "Floor", bounds, -.08, .16, floor_finish, true)
			slab(game, "Ceiling", bounds, HEIGHT + .06, .12, game.white_material, false)
	var outline: Array = BOUNDARIES[floor_index]
	for i in outline.size():
		var a: Array = outline[i]
		var b: Array = outline[(i + 1) % outline.size()]
		add_wall(game, [a[0], a[1], b[0], b[1]], .42, paint)
	for segment in PARTITIONS[floor_index]:
		add_wall(game, segment, .18, paint)
	if connected:
		pass
	elif floor_index == 1:
		slab(game, "StairBoundary", STAIRS[floor_index], HEIGHT * .5, HEIGHT, colors.steel, true).hide()
	else:
		slab(game, "ClosedStairwell", STAIRS[floor_index], HEIGHT * .5, HEIGHT, colors.steel, true)
	for window in WINDOWS[floor_index]:
		var yaw: float = window[3] * PI * .5
		var inward := Vector3(sin(yaw), 0, cos(yaw))
		var curtain: StandardMaterial3D
		if floor_index == 1 and window[0] == 1470:
			curtain = game.ApartmentMaterials.surface("fabric", Color("f2ece1"), .95)
		game.PhotoHouse.window(game, point(window[0], window[1]) + inward * .23 + Vector3.UP * 1.58,
			yaw, window[2] * SCALE, curtain, game.white_material)
	match floor_index:
		0:
			game.PhotoHouse.closed_door(game, "WalkoutDoor", point(850, 159) + Vector3.BACK * .23,
				0.0, colors.oak, game.white_material)
		1:
			game.PhotoHouse.closed_door(game, "FrontDoor", point(850, 1187) + Vector3.FORWARD * .23,
				PI, colors.blue, game.white_material)
			game.PhotoHouse.closed_door(game, "SideDoor", point(230, 743) + Vector3.RIGHT * .23,
				PI * .5, colors.oak, game.white_material)
	for item in FURNITURE[floor_index]:
		var bounds := Rect2(item[1] - item[3] * .5, item[2] - item[4] * .5, item[3], item[4])
		if item[0] == "DiningTable":
			slab(game, item[0], bounds, .73, .12, colors.oak, true)
		else:
			slab(game, item[0], bounds, item[5] * .5, item[5], colors[item[6]], true)
	match floor_index:
		0:
			game._create_sofa(point(815, 233) / game.APARTMENT_SCALE, PI, Color("426966"))
		1:
			furnish_first_floor(game)
			furnish_entry_and_stairs(game, colors.blue, not connected)
			furnish_tv_and_music_rooms(game, colors.blue)
		2:
			for bed in [[378,834,0.0],[1325,366,-PI*.5],[1351,830,-PI*.5]]:
				game._create_bed(point(bed[0], bed[1]) / game.APARTMENT_SCALE, bed[2], Color("7186a5"))
	for i in TOILETS[floor_index].size():
		var p: Array = TOILETS[floor_index][i]
		game._create_toilet(i + 1, point(p[0], p[1]) / game.APARTMENT_SCALE, p[2])
	for room in LABELS[floor_index]:
		var light := OmniLight3D.new()
		light.position = point(room[1], room[2]) + Vector3.UP * 2.58
		light.light_color = Color("fff0d8")
		light.light_energy = .8
		light.omni_range = 7.8
		game.add_child(light)
	map_overlay(game, floor_index)


static func furnish_first_floor(game: Node3D) -> void:
	var props = game.PhotoHouse
	var ivory: StandardMaterial3D = game._material(Color("f3ead6"), .72)
	var charcoal: StandardMaterial3D = game._material(Color("39372f"), .87)
	var walnut: StandardMaterial3D = game.ApartmentMaterials.surface("wood", Color("886042"), .76)
	var brass: StandardMaterial3D = game._material(Color("b48b4d"), .33)
	brass.metallic = .65

	# The fireplace and shelves share a local frame along the east wall.
	var hearth := Node3D.new()
	hearth.name = "FireplaceAndBookshelves"
	hearth.position = point(1458, 421)
	hearth.rotation.y = -PI * .5
	game.add_child(hearth)
	props.child(game, hearth, Vector3(0, 1.44, .04), Vector3(7.5, 2.88, .16), charcoal)
	props.child(game, hearth, Vector3(0, .06, .72), Vector3(3.16, .12, 1.03), charcoal, true)
	for side in [-1.0, 1.0]:
		props.child(game, hearth, Vector3(side * 1.33, .74, .8), Vector3(.24, 1.48, .17), ivory)
		props.child(game, hearth, Vector3(side * 1.33, .13, .83), Vector3(.34, .26, .23), ivory)
		props.child(game, hearth, Vector3(side * 1.33, 1.38, .84), Vector3(.34, .18, .23), ivory)
	props.child(game, hearth, Vector3(0, 1.24, .78), Vector3(2.58, .48, .21), ivory)
	props.child(game, hearth, Vector3(0, 1.52, .79), Vector3(3.05, .12, .59), ivory)
	props.child(game, hearth, Vector3(0, 2.05, .27), Vector3(2.37, .92, .13), ivory)
	var mirror: MeshInstance3D = props.cylinder(game, hearth, Vector3(0, 2.05, .35), .41, .025,
		game._material(Color("a5b6ac"), .14))
	mirror.rotation.x = PI * .5
	mirror.scale.x = 2.25
	var bindings: Array[StandardMaterial3D] = []
	for tint in ["85483d", "5e6859", "3e5468", "a68251", "b5a487"]:
		bindings.append(game._material(Color(tint), .9))
	for side in [-1.0, 1.0]:
		for tier in range(3):
			var shelf_y := 1.12 + .48 * tier
			props.child(game, hearth, Vector3(side * 2.6, shelf_y, .37), Vector3(1.96, .065, .52), ivory)
			for book in range(12):
				var height := .19 + .046 * ((book * 3 + tier) % 5)
				props.child(game, hearth, Vector3(side * 2.6 - .86 + book * .148, shelf_y + .033 + height * .5, .41),
					Vector3(.105 + .012 * (book % 3), height, .23), bindings[(book + tier) % bindings.size()])
			props.child(game, hearth, Vector3(side * 2.6 + .52, shelf_y + .15, .60),
				Vector3(.26, .25, .035), brass)
	game._create_sofa(point(1248, 420) / game.APARTMENT_SCALE, -PI * .5, Color("eee1c8"))
	var rug: StandardMaterial3D = game._material(Color("526981"), .98)
	slab(game, "LivingRoomRug", Rect2(1211, 321, 227, 199), .014, .022, rug, false)
	for border in [Rect2(1217,327,215,4), Rect2(1217,511,215,4), Rect2(1217,331,4,180), Rect2(1428,331,4,180)]:
		slab(game, "RugBorder", border, .026, .004, brass, false)
	slab(game, "CoffeeTable", Rect2(1303,385,57,78), .48, .12, walnut, true)
	for x in [1310, 1353]:
		for z in [393, 455]:
			slab(game, "CoffeeTableLeg", Rect2(x - 2, z - 2, 4, 4), .23, .46, walnut, false)
	for chair in [[1392,314,1.1,"ac8074"], [1390,527,2.05,"805637"]]:
		var armchair: Node3D = game._create_box("FiresideArmchair", point(chair[0], chair[1]) + Vector3.UP * .31,
			Vector3(.83, .56, .82), game._material(Color(chair[3]), .92), true)
		armchair.rotation.y = chair[2]
		var upholstery: StandardMaterial3D = game._material(Color(chair[3]), .92)
		props.child(game, armchair, Vector3(0, .52, .33), Vector3(.83, .66, .17), upholstery, true)
		for side in [-1.0, 1.0]:
			props.child(game, armchair, Vector3(side * .36, .34, 0), Vector3(.14, .26, .69), upholstery)
	props.frame(game, point(1190, 169) + Vector3.UP * 1.73, 0.0, Vector2(.72, .56), 11)
	props.frame(game, point(1300, 663) + Vector3.UP * 1.72, PI, Vector2(.58, .76), 19)

	var stone: StandardMaterial3D = game._material(Color("383531"), .37)
	slab(game, "Countertop", Rect2(250,193,75,355), .963, .054, stone, false)
	slab(game, "IslandCountertop", Rect2(460,353,130,166), 1.041, .064, stone, false)
	for z in range(212, 540, 47):
		slab(game, "CabinetPanel", Rect2(322,z,2,42), .47, .69, ivory, false)
		slab(game, "CabinetPull", Rect2(324,z + 13,3,16), .73, .034, brass, false)
	slab(game, "FarmhouseSink", Rect2(270,293,53,94), 1.004, .10, ivory, false)
	slab(game, "SinkBasin", Rect2(274,302,43,75), 1.056, .009, stone, false)
	slab(game, "Faucet", Rect2(270,335,3,3), 1.18, .29, brass, false)
	slab(game, "FaucetSpout", Rect2(270,335,13,3), 1.32, .031, brass, false)
	slab(game, "RangeHood", Rect2(411,170,104,57), 2.06, .21, ivory, false)
	slab(game, "HoodChimney", Rect2(430,168,66,40), 2.48, .65, ivory, false)
	for corner in [[796,331],[862,331],[796,457],[862,457]]:
		slab(game, "DiningTableLeg", Rect2(corner[0] - 3, corner[1] - 3, 6, 6), .35, .70, walnut, false)
	for seat in [[767,360,-PI*.5],[767,422,-PI*.5],[890,360,PI*.5],[890,422,PI*.5]]:
		game._create_chair(point(seat[0], seat[1]) / game.APARTMENT_SCALE, seat[2], Color("d4bc9a"))
	for z in [365, 424]:
		slab(game, "PlaceMat", Rect2(800,z,26,23), .796, .012, rug, false)
		slab(game, "PlaceMat", Rect2(833,z,26,23), .796, .012, ivory, false)
	pendant(game, point(525, 394), brass, false)
	pendant(game, point(525, 476), brass, false)
	pendant(game, point(829, 394), brass, true)
	pendant(game, point(1295, 421), brass, true)


static func pendant(game: Node3D, location: Vector3, brass: StandardMaterial3D, cluster: bool) -> void:
	var props = game.PhotoHouse
	var fixture := Node3D.new()
	fixture.name = "Chandelier" if cluster else "IslandPendant"
	fixture.position = location
	game.add_child(fixture)
	var glow: StandardMaterial3D = game._material(Color("ffe1aa"), .23, true)
	props.cylinder(game, fixture, Vector3(0, 2.87, 0), .14, .045, brass)
	props.cylinder(game, fixture, Vector3(0, 2.65, 0), .017, .44, brass)
	var bulbs := 6 if cluster else 1
	for index in range(bulbs):
		var angle := TAU * index / bulbs
		var offset := Vector3(cos(angle), 0, sin(angle)) * (.36 if cluster else 0.0)
		if cluster:
			var arm: MeshInstance3D = props.cylinder(game, fixture, offset * .5 + Vector3.UP * 2.44, .018, .38, brass)
			arm.rotation = Vector3(0, -angle, PI * .5)
		props.cylinder(game, fixture, offset + Vector3.UP * 2.45, .08, .046, brass)
		var bulb := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = .075
		sphere.height = .195
		bulb.mesh = sphere
		bulb.material_override = glow
		bulb.position = offset + Vector3.UP * 2.56
		fixture.add_child(bulb)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 2.55, 0)
	light.light_color = Color("ffc98d")
	light.light_energy = .6 if cluster else .38
	light.omni_range = 5.0
	fixture.add_child(light)


static func furnish_entry_and_stairs(game: Node3D, blue: StandardMaterial3D, decorative_stairs: bool = true) -> void:
	var props = game.PhotoHouse
	var door: Node3D = game.get_node("FrontDoor")
	var ivory: StandardMaterial3D = game._material(Color("f0e6d3"), .81)
	var pane: StandardMaterial3D = game._material(Color("adc8b9"), .38, true)
	for row in range(3):
		for column in range(3):
			props.child(game, door, Vector3((column - 1) * .346, 1.39 + row * .293, .071),
				Vector3(.317, .263, .04), pane)
	for side in [-1.0, 1.0]:
		props.child(game, door, Vector3(side * .28, .47, .061), Vector3(.48, .52, .031), blue)
		props.child(game, door, Vector3(side * .28, .47, .081), Vector3(.40, .44, .024), blue)
	var linen: StandardMaterial3D = game.ApartmentMaterials.surface("fabric", Color("cabca0"), .98)
	slab(game, "EntryRunner", Rect2(810,866,73,228), .016, .025, linen, false)
	slab(game, "Doormat", Rect2(807,1126,86,40), .017, .028, game.wood_material, false)
	pendant(game, point(848, 1105), game.wood_material, false)
	props.frame(game, point(789, 819) + Vector3.UP * 1.63, PI * .5, Vector2(.48,.70), 12)

	var tile: StandardMaterial3D = game.ApartmentMaterials.surface("tile", Color("465561"), .85)
	slab(game, "SideEntrySlate", Rect2(230,572,199,284), .012, .018, tile, false)
	slab(game, "SideEntryBlueWall", Rect2(236,573,190,5), HEIGHT * .5, HEIGHT, blue, false)
	slab(game, "CoatRail", Rect2(250,578,136,5), 1.84, .12, ivory, false)
	for coat in [[267, .50, "934e51"], [304, .66, "334657"], [341, .56, "9f8765"]]:
		var coat_mat: StandardMaterial3D = game.ApartmentMaterials.surface("fabric", Color(coat[2]), .98)
		slab(game, "HangingCoat", Rect2(coat[0] - 10,583,20,11), 1.66 - coat[1] * .5, coat[1], coat_mat, false)
	slab(game, "ShoeBench", Rect2(251,794,108,41), .23, .46, ivory, true)
	props.frame(game, point(662, 702) + Vector3.UP * 1.68, -PI * .5, Vector2(.54,.59), 9)

	if not decorative_stairs:
		return
	var pink: StandardMaterial3D = game.ApartmentMaterials.surface("fabric", Color("b8817b"), .95)
	var burgundy: StandardMaterial3D = game._material(Color("834748"), .95)
	var treads: StandardMaterial3D = game.ApartmentMaterials.surface("wood", Color("bb9266"), .76)
	var stairs: Rect2 = STAIRS[1]
	var tread_depth := stairs.size.y / 13.0
	for index in range(13):
		var z := stairs.end.y - (index + 1) * tread_depth
		var top := (index + 1) * .205
		slab(game, "StairRiser", Rect2(stairs.position.x, z, stairs.size.x, tread_depth), top * .5, top, ivory, false)
		slab(game, "OakTread", Rect2(stairs.position.x, z, stairs.size.x, tread_depth), top + .018, .036, treads, false)
		slab(game, "PinkStairRunner", Rect2(932,z,72,tread_depth + .15), top + .042, .012, pink, false)
		slab(game, "RunnerRiser", Rect2(932,z + tread_depth,72,.8), top - .065, .205, pink, false)
		for x in [950, 986]:
			var motif := slab(game, "RunnerDiamond", Rect2(x - 4, z + tread_depth * .5 - 4, 8, 8),
				top + .05, .006, burgundy, false)
			motif.rotation.y = PI * .25
		if index < 9:
			props.cylinder(game, game, point(907, z + tread_depth * .5) + Vector3.UP * (top + .45),
				.036, .84, ivory)
	var lower := point(907, stairs.end.y) + Vector3.UP * .94
	var upper := point(907, 725) + Vector3.UP * 2.77
	var rail: MeshInstance3D = props.cylinder(game, game, (lower + upper) * .5, .062,
		lower.distance_to(upper), game.dark_material)
	rail.quaternion = Quaternion(Vector3.UP, (upper - lower).normalized())
	slab(game, "StairGate", Rect2(903,972,130,4), .81, .09, game.dark_material, false)
	for x in range(907, 1033, 12):
		props.cylinder(game, game, point(x, 974) + Vector3.UP * .44, .034, .82, ivory)


static func furnish_tv_and_music_rooms(game: Node3D, blue: StandardMaterial3D) -> void:
	var props = game.PhotoHouse
	var ivory: StandardMaterial3D = game._material(Color("ede5d4"), .79)
	var brass: StandardMaterial3D = game._material(Color("ae8955"), .32)
	brass.metallic = .6
	var teal: StandardMaterial3D = game._material(Color("344f47"), .9)
	var walnut: StandardMaterial3D = game.wood_material

	# The lounge occupies the plan's gym, beside the stairs.
	for section in range(4):
		var z := 863 + section * 31
		slab(game, "BlueCabinetPanel", Rect2(1393,z,5,27), .39, .57, blue, false)
		slab(game, "CabinetKnob", Rect2(1390,z + 8,5,3), .57, .05, brass, false)
	slab(game, "TVFrame", Rect2(1448,851,8,84), 1.49, 1.12, game.dark_material, false)
	slab(game, "TVScreen", Rect2(1446,854,2,78), 1.49, 1.01, game._material(Color("233239"), .2), false)
	slab(game, "BlueBookcase", Rect2(1448,941,10,39), 1.72, 1.86, blue, false)
	for row in range(3):
		slab(game, "BlueShelf", Rect2(1434,941,22,39), .99 + row * .55, .06, blue, false)
		for index in range(5):
			var height := .18 + .04 * ((index * 3 + row) % 4)
			slab(game, "ShelfBook", Rect2(1439,943 + index * 6,11,4), 1.02 + row * .55 + height * .5, height,
				ivory if index % 2 == 0 else teal, false)
	game._create_sofa(point(1244, 923) / game.APARTMENT_SCALE, -PI * .5, Color("ece6d7"))
	slab(game, "WindowSeat", Rect2(1408,790,50,63), .24, .48, ivory, true)
	var glass: StandardMaterial3D = game._material(Color("a5b9b1"), .18)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color.a = .49
	slab(game, "GlassCoffeeTable", Rect2(1292,884,62,75), .46, .05, glass, true)
	for x in [1294, 1351]:
		slab(game, "CoffeeTableFrame", Rect2(x - 2,884,4,75), .44, .10, brass, false)
		for z in [888, 956]:
			props.cylinder(game, game, point(x,z) + Vector3.UP * .21, .047, .42, brass)
	for z in [886, 957]:
		slab(game, "CoffeeTableFrame", Rect2(1292,z - 2,62,4), .44, .10, brass, false)
	var rug := MeshInstance3D.new()
	rug.name = "GreenFloralRug"
	var rug_mesh := PlaneMesh.new()
	rug_mesh.size = Vector2(179, 166) * SCALE
	rug.mesh = rug_mesh
	rug.position = point(1298.5, 926) + Vector3.UP * .024
	rug.material_override = floral_rug(game)
	game.add_child(rug)
	pendant(game, point(1310, 921), brass, true)

	slab(game, "MusicRoomGreenWall", Rect2(246,1088,400,8), HEIGHT * .5, HEIGHT, teal, false)
	slab(game, "DigitalPiano", Rect2(344,1045,112,33), .834, .11, game.dark_material, false)
	for key in range(28):
		var x := 350.0 + key * 3.6
		slab(game, "WhiteKey", Rect2(x,1046,3.3,19), .897, .021, ivory, false)
		if key % 7 not in [2, 6]:
			slab(game, "BlackKey", Rect2(x + 2.4,1055,2.3,10), .924, .031, game.dark_material, false)
	for index in range(3):
		var x := 330.0 + index * 58.0
		var root := Node3D.new()
		root.name = "WallGuitar"
		root.position = point(x, 1085) + Vector3.UP * (1.5 + .07 * (index % 2))
		game.add_child(root)
		var body: StandardMaterial3D = ivory if index == 1 else walnut
		for part in [[0.0,.24,1.18],[.22,.17,1.05]]:
			var lobe: MeshInstance3D = props.cylinder(game, root, Vector3(0,part[0],0), part[1], .10, body)
			lobe.rotation.x = PI * .5
			lobe.scale.z = part[2]
		var soundhole: MeshInstance3D = props.cylinder(game, root, Vector3(0,.15,-.055), .080, .014, game.dark_material)
		soundhole.rotation.x = PI * .5
		props.child(game, root, Vector3(0,.43,-.063), Vector3(.077,.53,.036), walnut)
		props.child(game, root, Vector3(0,.724,-.063), Vector3(.12,.16,.047), walnut)
		props.child(game, root, Vector3(0,-.096,-.063), Vector3(.19,.048,.024), game.dark_material)
		for string_index in range(5):
			props.child(game, root, Vector3((string_index - 2) * .011,.29,-.089), Vector3(.002,.73,.002), brass)


static func floral_rug(game: Node3D) -> StandardMaterial3D:
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 256 256">'
	svg += '<rect width="256" height="256" fill="#4c694e"/><rect x="12" y="12" width="232" height="232" fill="#e8dfcd"/>'
	for row in range(4):
		for column in range(4):
			var center := Vector2(43 + column * 56, 43 + row * 56)
			var tint := "#57795e" if (row + column) % 2 == 0 else "#91ac95"
			svg += '<g transform="translate(%d,%d) rotate(%d)" fill="%s">' % [center.x, center.y, (row * 3 + column) * 35, tint]
			svg += '<path d="M0 18 Q8 4 0 -6 Q-1 4 -9 7 Q-6 9 0 7 Q-5 12 0 18 M2 13 Q9 9 12 4 Q15 12 2 13"/>'
			svg += '<circle cy="-10" r="5"/><circle cx="-6" cy="-13" r="5"/><circle cy="-17" r="5"/><circle cx="6" cy="-13" r="5"/></g>'
	var image := Image.new()
	image.load_svg_from_string(svg + "</svg>")
	image.generate_mipmaps()
	var material: StandardMaterial3D = game._material(Color.WHITE, .98)
	material.albedo_texture = ImageTexture.create_from_image(image)
	return material


static func cut_hole(bounds: Rect2, hole: Rect2) -> Array[Rect2]:
	return [Rect2(bounds.position, Vector2(bounds.size.x,hole.position.y-bounds.position.y)),
		Rect2(bounds.position.x,hole.end.y,bounds.size.x,bounds.end.y-hole.end.y),
		Rect2(bounds.position.x,hole.position.y,hole.position.x-bounds.position.x,hole.size.y),
		Rect2(hole.end.x,hole.position.y,bounds.end.x-hole.end.x,hole.size.y)]


static func slab(game: Node3D, prop_name: String, bounds: Rect2, y: float, height: float, mat: StandardMaterial3D, solid: bool) -> Node3D:
	var center := bounds.get_center()
	return game._create_box(prop_name, point(center.x, center.y) + Vector3.UP * y,
		Vector3(bounds.size.x * SCALE, height, bounds.size.y * SCALE), mat, solid)


static func add_wall(game: Node3D, line: Array, width: float, mat: StandardMaterial3D) -> void:
	game._create_wall(point(line[0], line[1]), point(line[2], line[3]), width, HEIGHT, 0.0, mat)


static func map_overlay(game: Node3D, floor_index: int) -> void:
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="650" height="545" viewBox="200 130 1300 1090">'
	svg += '<polygon fill="#d6c4aa" stroke="#523e37" stroke-width="22" points="'
	for p in BOUNDARIES[floor_index]:
		svg += "%s,%s " % p
	svg += '"/>'
	for line in PARTITIONS[floor_index]:
		svg += '<path d="M %s %s L %s %s" stroke="#523e37" stroke-width="13"/>' % line
	var stairs: Rect2 = STAIRS[floor_index]
	svg += '<rect x="%s" y="%s" width="%s" height="%s" fill="#665558"/>' % [
		stairs.position.x, stairs.position.y, stairs.size.x, stairs.size.y]
	for item in FURNITURE[floor_index]:
		svg += '<rect x="%s" y="%s" width="%s" height="%s" fill="#9f8575"/>' % [
			item[1] - item[3] * .5, item[2] - item[4] * .5, item[3], item[4]]
	var drawing := Image.new()
	drawing.load_svg_from_string(svg + "</svg>")
	var overlay := MeshInstance3D.new()
	overlay.name = "FloorplanOverlay"
	overlay.set_meta("floorplan_overlay",true)
	var plane := PlaneMesh.new()
	plane.size = SIZE
	overlay.mesh = plane
	overlay.position = Vector3(SIZE.x * .5, .012, SIZE.y * .5)
	var material := StandardMaterial3D.new()
	material.albedo_texture = ImageTexture.create_from_image(drawing)
	overlay.material_override = material
	overlay.hide()
	game.add_child(overlay)
