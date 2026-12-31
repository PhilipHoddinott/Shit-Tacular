extends RefCounted
## Photos provide furnishings; the user's adjacency diagram determines room placement.
## Stairs are a sealed future area. Two game-only bonus loos share the bathroom.
## Coordinates are world metres, unlike the scaled helpers used by the older maps.
const SIZE := Vector2(34, 16)
const HEIGHT := 3.2
const Materials = preload("res://scripts/apartment_materials.gd")
const Polish = preload("res://scripts/apartment_polish.gd")

static func spawns() -> Array[Vector3]:
	return [Vector3(8, .05, 14), Vector3(3, .05, 7), Vector3(16.5, .05, 14), Vector3(15.5, .05, 2.6), Vector3(21, .05, 3), Vector3(30, .05, 4), Vector3(30, .05, 12), Vector3(9, .05, 11)]

static func doorways() -> Array[Vector3]:
	return [Vector3(3.5, .05, 8), Vector3(17.2, .05, 8), Vector3(19, .05, 4.5), Vector3(22.5, .05, 8), Vector3(26, .05, 4.5)]

static func boundary_doors() -> Dictionary:
	# The marked kitchen doorway leads to the future stairs; the TV-room door is outside.
	return {"FutureStairsDoor": Vector3(17.3,0,.05), "TVExteriorDoor": Vector3(17.3,0,15.95)}

static func room_bounds() -> Dictionary:
	# These relationships follow the sketch; the dimensions leave room for combat.
	return {"office": Rect2(0,0,8,8), "stairs": Rect2(8,0,3,8),
		"kitchen": Rect2(11,0,8,8), "hallway": Rect2(19,0,7,8),
		"tv_room": Rect2(0,8,19,8), "bathroom": Rect2(19,8,7,8),
		"bedroom": Rect2(26,0,8,16)}

static func build(g: Node3D) -> void:
	var cream: StandardMaterial3D = g._material(Color("e9e3d5"), .93)
	var trim: StandardMaterial3D = g._material(Color("fff4df"), .8)
	var wood: StandardMaterial3D = Materials.surface("wood", Color("b68b55"), .72)
	var green: StandardMaterial3D = Materials.surface("fabric", Color("314e43"), .98)
	box(g, "Floor", Vector3(17, -.09, 8), Vector3(34.3, .18, 16.3), parquet(g), true)
	box(g, "Ceiling", Vector3(17, HEIGHT+.07, 8), Vector3(34, .14, 16), trim)
	map_overlay(g)
	for s in [[0,0,16.5,0],[18.1,0,34,0],[34,0,34,16],
		[34,16,18.1,16],[16.5,16,0,16],[0,16,0,0],
		[8,0,8,8],[11,0,11,8],
		[0,8,2.5,8],[4.5,8,11.5,8],
		[15.2,8,16.2,8],[18.2,8,21.5,8],[23.5,8,26,8],
		[19,0,19,3.5],[19,5.5,19,16],
		[26,0,26,3.5],[26,5.5,26,16]]:
		wall(g, Vector2(s[0],s[1]), Vector2(s[2],s[3]), cream, trim)
	closed_door(g,"FutureStairsDoor",boundary_doors().FutureStairsDoor,0,wood,trim)
	closed_door(g,"TVExteriorDoor",boundary_doors().TVExteriorDoor,PI,trim,trim)
	Polish.label(g.get_node("FutureStairsDoor"),"STAIRS\nCOMING LATER",Vector3(0,1.8,.07),0,32,Color("fff4df"),.006)
	# The kitchen is above the TV room, with the photographed pass-through between them.
	wall(g, Vector2(11.5,8), Vector2(15.2,8), cream, trim, 1.06)
	box(g,"PassThroughHeader",Vector3(13.35,2.87,8),Vector3(3.9,.66,.22),cream)
	box(g,"PassThroughSill",Vector3(13.35,1.09,8),Vector3(4,.08,.48),wood)
	for p in doorways():
		var along_x: bool = p.z == 8
		var opening := Node3D.new()
		g.add_child(opening)
		opening.position = p
		opening.rotation.y = 0 if along_x else PI*.5
		child(g,opening,Vector3(0,2.9,0),Vector3(2,.6,.22),cream)
		for side in [-1,1]:
			child(g,opening,Vector3(side*1.03,1.3,0),Vector3(.10,2.6,.29),trim)
		child(g,opening,Vector3(0,2.61,0),Vector3(2.16,.12,.29),trim)
	# Tall green curtains and white framed windows surround the TV / dining room.
	window(g,Vector3(.15,1.86,11.4),PI*.5,3.1,green,trim)
	window(g,Vector3(3.3,1.86,15.85),PI,3.1,green,trim)
	window(g,Vector3(10.7,1.86,15.85),PI,2.6,green,trim)
	var purple := Materials.surface("fabric",Color("673252"),.98)
	window(g,Vector3(14.9,1.86,15.85),PI,1.6,purple,trim)
	box(g,"PurpleWindowCurtain",Vector3(14.9,1.7,15.68),Vector3(1.45,1.8,.035),purple)
	window(g,Vector3(4.2,1.86,.15),0,2.8,green,trim)
	window(g,Vector3(12.4,1.9,.15),0,1.9,green,trim)
	window(g,Vector3(23,1.9,.15),0,2.0,null,trim)
	window(g,Vector3(33.85,1.86,5),-PI*.5,2.6,green,trim)
	window(g,Vector3(24.3,2.2,15.85),PI,1.4,null,trim)
	place(g,sectional.bind(g),Vector3(0,0,8))
	mushroom(g,Vector3(3.4,0,12.3))
	# Low oak media cabinet and a dense, staggered wall gallery.
	var media := box(g,"MediaCabinet",Vector3(18.38,.37,10.35),Vector3(.8,.74,3.7),wood,true)
	for z in [-1.2,-.4,.4,1.2]:
		child(g,media,Vector3(-.414,0,z),Vector3(.025,.57,.7),trim)
	box(g,"Television",Vector3(18.24,1.3,10.35),Vector3(.10,1.1,2.2),g.dark_material,true)
	box(g,"TVScreen",Vector3(18.18,1.3,10.35),Vector3(.012,.98,2.06),g._material(Color("203d47"),.2))
	for row in range(3):
		for col in range(6):
			frame(g,Vector3(18.85,1.35+row*.56,8.65+col*.64),-PI*.5,Vector2(.49,.4),row*6+col)
	frame(g,Vector3(.18,1.95,14.5),PI*.5,Vector2(1.65,1.3),21)
	fan(g,Vector3(5.5,2.95,12.2))
	# The photo shows a purple-curtained WINDOW, then shoes and a separate white door.
	box(g,"EntryMirrorFrame",Vector3(13.3,1.35,15.82),Vector3(.52,1.9,.09),wood)
	box(g,"EntryMirror",Vector3(13.3,1.35,15.76),Vector3(.43,1.8,.018),g._material(Color("8faeac"),.15))
	var rack := box(g,"ShoeRack",Vector3(15.9,.25,15.4),Vector3(1,.08,.52),wood,true)
	child(g,rack,Vector3(0,.25,0),Vector3(1,.06,.52),wood)
	for i in range(6):
		box(g,"Shoes",Vector3(15.48+i*.16,.32,15.36),Vector3(.13,.15,.35),g.dark_material)
	place(g,dining.bind(g,wood),Vector3(11,0,1))
	place(g,kitchen.bind(g,wood,trim),Vector3(7,0,-8))
	place(g,office.bind(g,wood),Vector3(-12,0,0))
	place(g,bedroom.bind(g,wood,green),Vector3(14,0,-8))
	services(g,wood,trim)
	# Warm practical fixtures with a cool daylight fill from the windows.
	for p in [Vector2(4,4),Vector2(14.5,4),Vector2(22,4),Vector2(5,12),Vector2(13.5,12),Vector2(22.5,11),Vector2(22.5,14),Vector2(30,4),Vector2(30,11)]:
		var light := OmniLight3D.new()
		light.position = Vector3(p.x,2.8,p.y)
		light.light_color = Color("ffedcf")
		light.light_energy = .64
		light.omni_range = 7.5
		light.omni_attenuation = 1.25
		g.add_child(light)
		cylinder(g, g, Vector3(p.x,3.08,p.y),.28,.08,trim)
	# The shared navigation builder samples the actual walls and furniture after physics sync.
	for p in spawns()+doorways():
		g.nav_graph.add_point(g.nav_graph.get_point_count(),p)

static func place(g: Node3D, build_furniture: Callable, offset: Vector3) -> void:
	# Furniture keeps its existing dimensions; whole rooms move without scaling colliders.
	var before := g.get_children()
	build_furniture.call()
	for node in g.get_children():
		if node is Node3D and node not in before:
			node.position += offset

static func closed_door(g: Node3D, door_name: String, p: Vector3, yaw: float, panel: Material, trim: Material) -> void:
	var root := Node3D.new()
	root.name = door_name
	root.position = p
	root.rotation.y = yaw
	g.add_child(root)
	# Closed leaves fill genuine wall openings and keep the arena enclosed.
	child(g,root,Vector3(0,1.25,0),Vector3(1.48,2.5,.1),panel,true)
	for side in [-1,1]:
		child(g,root,Vector3(side*.8,1.3,0),Vector3(.12,2.6,.24),trim,true)
	child(g,root,Vector3(0,2.6,0),Vector3(1.72,.14,.24),trim,true)
	child(g,root,Vector3(0,2.94,0),Vector3(1.72,.52,.18),trim,true)
	var brass: Material = g._material(Color("a28c55"),.28)
	child(g,root,Vector3(-.54,1.06,.065),Vector3(.11,.2,.025),brass)
	var knob := cylinder(g,root,Vector3(-.54,1.06,.12),.055,.08,brass)
	knob.rotation.x = PI*.5
	child(g,root,Vector3(-.54,1.45,.065),Vector3(.095,.12,.025),brass)

static func box(g: Node3D, name: String, p: Vector3, size: Vector3, mat: Material, solid: bool = false) -> Node3D:
	var result: Node3D = g._create_box(name,p,size,mat if mat is StandardMaterial3D else g.white_material,solid)
	if mat is ShaderMaterial:
		(result.get_child(0) as MeshInstance3D).material_override = mat
	return result

static func child(g: Node3D, parent: Node3D, p: Vector3, size: Vector3, mat: Material, solid: bool = false) -> void:
	g._create_child_box(parent,p,size,mat,solid)

static func wall(g: Node3D, a: Vector2, b: Vector2, mat: Material, trim: Material, height: float = HEIGHT) -> void:
	var length := a.distance_to(b)
	var body := box(g,"PhotoWall",Vector3((a.x+b.x)/2,height/2,(a.y+b.y)/2),Vector3(length+.18,height,.18),mat,true)
	body.rotation.y = -atan2(b.y-a.y,b.x-a.x)
	child(g,body,Vector3(0,-height/2+.09,0),Vector3(length,.18,.24),trim)
	if height == HEIGHT:
		child(g,body,Vector3(0,height/2-.09,0),Vector3(length,.18,.27),trim)

static func cylinder(g: Node3D, parent: Node3D, p: Vector3, radius: float, height: float, mat: Material, top: float = -1) -> MeshInstance3D:
	var v := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = radius
	mesh.top_radius = radius if top < 0 else top
	mesh.height = height
	mesh.radial_segments = 24
	v.mesh = mesh
	v.position = p
	v.material_override = mat
	parent.add_child(v)
	return v

static func parquet(g: Node3D) -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = """shader_type spatial;
varying vec3 world_position;
void vertex(){world_position=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){
 vec2 p=world_position.xz*1.6;
 vec2 tile=floor(p); vec2 q=fract(p);
 if(mod(tile.x+tile.y,2.0)>0.5){q=q.yx;}
 float plank=floor(q.x*4.0); vec2 uv=vec2(fract(q.x*4.0),q.y);
 float seed=fract(sin(dot(tile+plank,vec2(12.9898,78.233)))*43758.5453);
 float grain=sin(uv.y*85.0+sin(uv.x*9.0)*1.8)*0.012*clamp(1.0-fwidth(uv.y)*85.0,0.0,1.0);
 vec2 aa=max(fwidth(uv),vec2(0.008));
 float edge=smoothstep(0.0,aa.x+0.015,uv.x)*(1.0-smoothstep(0.985-aa.x,1.0,uv.x));
 edge*=smoothstep(0.0,aa.y+0.008,uv.y)*(1.0-smoothstep(0.992-aa.y,1.0,uv.y));
 ALBEDO=mix(vec3(0.48,0.32,0.18),vec3(0.64,0.43,0.23)+seed*0.16+grain,edge);
 ROUGHNESS=0.76;
}"""
	var mat := ShaderMaterial.new()
	mat.shader = shader
	return mat

static func map_overlay(g: Node3D) -> void:
	var v := MeshInstance3D.new()
	v.name = "FloorplanOverlay"
	var plane := PlaneMesh.new()
	plane.size = SIZE
	v.mesh = plane
	v.position = Vector3(SIZE.x*.5,.012,SIZE.y*.5)
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = load("res://assets/photo_house_plan.svg")
	v.material_override = mat
	v.visible = false
	g.add_child(v)

static func window(g: Node3D, p: Vector3, yaw: float, width: float, curtain: Material, trim: Material) -> void:
	var root := Node3D.new()
	root.name = "CurtainedWindow"
	root.position = p
	root.rotation.y = yaw
	g.add_child(root)
	child(g,root,Vector3.ZERO,Vector3(width,1.95,.08),trim)
	child(g,root,Vector3(0,0,.05),Vector3(width-.18,1.76,.018),g._material(Color("9abfb9"),.8,true))
	for x in [-width*.22,width*.22]:
		child(g,root,Vector3(x,.35,.065),Vector3(width*.37,.8,.01),g._material(Color("91aa7d"),.9))
	child(g,root,Vector3(0,0,.08),Vector3(.055,1.8,.04),trim)
	child(g,root,Vector3(0,0,.08),Vector3(width-.1,.055,.04),trim)
	child(g,root,Vector3(0,-1.0,.12),Vector3(width+.15,.09,.34),trim)
	child(g,root,Vector3(0,1.17,.1),Vector3(width+.5,.045,.07),g.dark_material)
	if curtain:
		for side in [-1,1]:
			for fold in range(5):
				child(g,root,Vector3(side*(width*.5-.34)+fold*.095-.19,-.07,.17+sin(fold*1.8)*.045),Vector3(.12,2.26,.09),curtain)

static func sectional(g: Node3D) -> void:
	var fabric := Materials.surface("fabric",Color("b05e3d"),.95)
	var seam: StandardMaterial3D = g._material(Color("d48a62"),.95)
	var sofa := box(g,"OrangeSectional",Vector3(3.5,.30,2.35),Vector3(4.6,.48,1.45),fabric,true)
	child(g,sofa,Vector3(0,.54,-.61),Vector3(4.6,.82,.25),fabric,true)
	for i in range(3):
		child(g,sofa,Vector3(-1.42+i*1.42,.30,.03),Vector3(1.35,.22,1.08),fabric)
		child(g,sofa,Vector3(-1.42+i*1.42,.64,-.4),Vector3(1.35,.63,.2),fabric)
		child(g,sofa,Vector3(-1.42+i*1.42,.42,.57),Vector3(1.32,.012,.016),seam)
	for x in [-2.23,2.23]:
		child(g,sofa,Vector3(x,.28,0),Vector3(.22,.58,1.45),fabric,true)
	# Reuse the game's rounded Blender upholstery, tinted to the reference's terracotta.
	for v in sofa.find_children("*","MeshInstance3D",true,false):
		v.hide()
	var rounded := preload("res://assets/models/living_sofa.glb").instantiate() as Node3D
	sofa.add_child(rounded)
	rounded.position.y = -.3
	rounded.rotation.y = PI
	rounded.scale = Vector3(2.0,1.05,1.65)
	for v: MeshInstance3D in rounded.find_children("*","MeshInstance3D",true,false):
		var part := str(v.name).to_lower()
		if "pillow" in part or "foot" in part or "shoe" in part:
			continue
		var color := Color("a85f3e")
		if "seam" in part or "perimeter" in part:
			color = Color("c48b65")
		v.material_override = Materials.surface("fabric",color,.95)
	box(g,"SectionalChaise",Vector3(5.1,.34,3.48),Vector3(1.4,.6,1.45),fabric,true)
	box(g,"ChaiseCushion",Vector3(5.1,.67,3.48),Vector3(1.3,.16,1.34),fabric)
	child(g,sofa,Vector3(-.6,.57,-.16),Vector3(.6,.48,.23),Materials.surface("fabric",Color("633c55"),.95))
	child(g,sofa,Vector3(1,.57,-.16),Vector3(.6,.48,.23),Materials.surface("fabric",Color("71836c"),.95))
	var blanket := box(g,"SofaThrow",Vector3(5.62,.75,3.53),Vector3(.4,.04,1.18),Materials.surface("fabric",Color("3b4a48"),.99))
	blanket.rotation.z = -.13

static func mushroom(g: Node3D, p: Vector3) -> void:
	var root := box(g,"MushroomStool",p+Vector3.UP*.28,Vector3(.66,.56,.66),g.white_material,true)
	root.get_child(0).hide()
	cylinder(g,root,Vector3(0,0,0),.35,.56,Materials.surface("fabric",Color("e8dfc9"),.96),.28)
	var cap := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = .54
	sphere.height = 1.08
	cap.mesh = sphere
	cap.scale = Vector3(1,.43,1)
	cap.position.y = .4
	cap.material_override = Materials.surface("fabric",Color("9f3346"),.95)
	root.add_child(cap)
	for i in range(8):
		var a := i*TAU/8
		cylinder(g,root,Vector3(cos(a)*.35,.585,sin(a)*.35),.065,.014,g.white_material)
	cylinder(g,root,Vector3(0,.637,0),.09,.014,g.white_material)

static func frame(g: Node3D, p: Vector3, yaw: float, size: Vector2, seed: int) -> void:
	var root := Node3D.new()
	root.name = "PhotoGalleryFrame"
	root.position = p
	root.rotation.y = yaw
	g.add_child(root)
	child(g,root,Vector3.ZERO,Vector3(size.x,size.y,.045),g.dark_material)
	child(g,root,Vector3(0,0,.027),Vector3(size.x-.055,size.y-.055,.012),g.white_material)
	var colors := [Color("b17752"),Color("58847d"),Color("7d8caa"),Color("a65e76"),Color("d3b26a")]
	child(g,root,Vector3(0,0,.036),Vector3(size.x*.78,size.y*.72,.008),g._material(colors[seed%5],.9))
	for i in range(4):
		var color: Color = colors[(seed+i+2)%5]
		child(g,root,Vector3(sin(seed+i*2.1)*size.x*.24,cos(seed*2+i)*size.y*.2,.045+i*.001),Vector3(size.x*.22,size.y*.26,.003),g._material(color,.9))

static func fan(g: Node3D, p: Vector3) -> void:
	var root := Node3D.new()
	root.name = "CeilingFan"
	root.position = p
	g.add_child(root)
	cylinder(g,root,Vector3(0,.1,0),.15,.3,g.dark_material)
	for i in range(5):
		var blade := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(.9,.035,.19)
		blade.mesh = mesh
		blade.position = Vector3(cos(i*TAU/5)*.57,0,sin(i*TAU/5)*.57)
		blade.rotation.y = -i*TAU/5
		blade.material_override = g.dark_material
		root.add_child(blade)
	cylinder(g,root,Vector3(0,-.12,0),.2,.18,g.white_material,.14)

static func dining(g: Node3D, wood: Material) -> void:
	var table := box(g,"PhotoDiningTable",Vector3(2.8,.85,10.8),Vector3(2.3,.13,1.5),wood,true)
	for x in [-.94,.94]:
		for z in [-.57,.57]:
			child(g,table,Vector3(x,-.43,z),Vector3(.09,.8,.09),wood)
	for data in [[1.15,10.8,-PI*.5],[4.45,10.8,PI*.5],[2.8,9.62,PI],[2.8,12,0]]:
		g._create_chair(Vector3(data[0]/2,0,data[1]/2),data[2],Color("bb925a"))
	cylinder(g,g,Vector3(2.8,1.03,10.8),.18,.24,g._material(Color("61939a"),.65))
	for i in range(3):
		box(g,"DiningBooks",Vector3(3.3,.97+i*.045,11),Vector3(.38,.04,.5),g._material(Color("a5544b").lightened(i*.15),.9))
	var hutch := box(g,"DiningHutch",Vector3(7.45,1.04,13.3),Vector3(2.1,2.08,.55),wood,true)
	hutch.rotation.y = -PI*.5
	for y in [-.5,.08,.65]:
		child(g,hutch,Vector3(0,y,.36),Vector3(2,.07,.42),wood)
		for i in range(4):
			cylinder(g,hutch,Vector3(-.7+i*.45,y+.12,.35),.09,.18,g.white_material)
	for i in range(18):
		var color := Color("c78049") if i%2 == 0 else Color("d0a867")
		cylinder(g,g,Vector3(.4+i*.29,2.75,7.14),.105,.025,g._material(color,.9)).rotation.x = PI*.5
	Polish.label(g,"PHOTO HOUSE",Vector3(2.35,2.3,7.14),0,40,Color("544b41"),.006)

static func kitchen(g: Node3D, wood: Material, trim: Material) -> void:
	var tile := Materials.surface("tile",Color("c9c4b4"),.8)
	box(g,"KitchenTile",Vector3(8,.012,12),Vector3(7.8,.018,7.8),tile)
	for p in [Vector3(11.32,.48,10),Vector3(9.8,.48,13.4)]:
		var size := Vector3(.9,.96,2.2) if p.x > 11 else Vector3(3.8,.96,.85)
		var counter := box(g,"PhotoKitchenCounter",p,size,trim,true)
		child(g,counter,Vector3(0,.51,0),Vector3(size.x+.08,.07,size.z+.08),wood)
		if p.x < 11:
			for x in [-1.35,-.45,.45,1.35]:
				child(g,counter,Vector3(x,0,-.44),Vector3(.84,.8,.035),wood)
				child(g,counter,Vector3(x,.25,-.48),Vector3(.23,.03,.04),g.dark_material)
	box(g,"KitchenSink",Vector3(10.4,1.04,13.4),Vector3(.95,.025,.56),g.dark_material)
	box(g,"SinkBasin",Vector3(10.4,1.055,13.4),Vector3(.8,.018,.43),g._material(Color("939f9a"),.24))
	box(g,"Tap",Vector3(10.4,1.23,13.65),Vector3(.055,.35,.055),g.white_material)
	var stove := box(g,"Stove",Vector3(11.3,.5,8.8),Vector3(.95,1,.9),trim,true)
	child(g,stove,Vector3(-.49,0,0),Vector3(.025,.7,.65),g.dark_material)
	for x in [-.23,.23]:
		for z in [-.23,.23]:
			cylinder(g,stove,Vector3(x,.52,z),.15,.025,g.dark_material)
	var fridge := box(g,"PhotoFridge",Vector3(7.25,1.02,8.7),Vector3(1.05,2.04,.95),trim,true)
	child(g,fridge,Vector3(0,.4,.49),Vector3(.98,.035,.015),g.dark_material)
	for y in [-.25,.65]:
		child(g,fridge,Vector3(.34,y,.52),Vector3(.04,.35,.06),g.dark_material)
	for i in range(4):
		child(g,fridge,Vector3(-.25+(i%2)*.35,-.35+floori(i/2.0)*.3,.5),Vector3(.22,.19,.015),g._material(Color("e0b677").darkened(i*.08),.9))
	box(g,"UpperCabinets",Vector3(11.52,2.35,10),Vector3(.65,1,2.2),wood,true)
	for i in range(3):
		box(g,"CupboardHandle",Vector3(11.16,2.2,9.3+i*.7),Vector3(.04,.16,.035),g.dark_material)
	frame(g,Vector3(8.7,2,8.14),0,Vector2(1.2,.72),8)

static func office(g: Node3D, wood: Material) -> void:
	var rug := box(g,"OfficePatternRug",Vector3(16,.025,4.7),Vector3(5.4,.025,4.5),Materials.surface("fabric",Color("5c707b"),.98))
	for side in [-1,1]:
		child(g,rug,Vector3(side*2.45,.02,0),Vector3(.1,.01,4.25),g._material(Color("c28b77"),.9))
	for x in range(5):
		for z in range(4):
			var motif := box(g,"RugMotif",Vector3(14+x,.045,3.2+z),Vector3(.22,.005,.22),g._material(Color("b89177"),.99))
			motif.rotation.y = PI*.25
	var desk := box(g,"OfficeDesk",Vector3(17.8,.82,1.3),Vector3(3.1,.12,.85),wood,true)
	for x in [-1.35,1.35]:
		child(g,desk,Vector3(x,-.4,0),Vector3(.08,.8,.7),g.dark_material)
	for x in [-.7,.5]:
		child(g,desk,Vector3(x,.47,0),Vector3(1,.62,.06),g.dark_material)
		child(g,desk,Vector3(x,.47,.037),Vector3(.91,.53,.012),g._material(Color("45636c"),.3,true))
	child(g,desk,Vector3(0,.09,.28),Vector3(.9,.04,.23),g.dark_material)
	box(g,"DeskChairSeat",Vector3(17.5,.5,2.5),Vector3(.75,.15,.7),g.dark_material,true)
	box(g,"DeskChairBack",Vector3(17.5,.9,2.8),Vector3(.75,.8,.12),g.dark_material,true)
	box(g,"OfficeBookcase",Vector3(19.4,1.1,5.5),Vector3(.7,2.2,2.4),wood,true)
	for i in range(5):
		box(g,"OfficeShelf",Vector3(19.02,.3+i*.42,5.5),Vector3(.1,.06,2.3),wood)
		for j in range(7):
			box(g,"OfficeBooks",Vector3(19.03,.47+i*.42,4.55+j*.28),Vector3(.24,.27,.17),g._material(Color.from_hsv(fmod(i*.19+j*.12,1),.36,.65),.9))
	for i in range(5):
		frame(g,Vector3(13+i*1.2,2.16,.16),0,Vector2(.7,.8),i+4)
	for i in range(14):
		cylinder(g,g,Vector3(12.18+i*.54,2.85,7.78),.035,.06,g._material(Color("ffdc8d"),.5,true))

static func bedroom(g: Node3D, wood: Material, green: Material) -> void:
	g._create_bed(Vector3(8.6,0,7.3),0,Color("354b48"))
	# Larger throw and mustard pillows echo the photographed unmade dark bed.
	box(g,"BedThrow",Vector3(17.2,.67,14.9),Vector3(1.32,.08,1.25),green)
	for x in [16.85,17.55]:
		box(g,"MustardPillow",Vector3(x,.73,13.95),Vector3(.56,.18,.4),Materials.surface("fabric",Color("c5a45b"),.95))
	box(g,"BedsideTable",Vector3(18.7,.35,14),Vector3(.65,.7,.65),wood,true)
	cylinder(g,g,Vector3(18.7,1.05,14),.04,.7,g.dark_material)
	cylinder(g,g,Vector3(18.7,1.43,14),.27,.35,g.white_material,.15)
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(18.7,1.5,14)
	lamp.light_color = Color("ffd28d")
	lamp.light_energy = .6
	lamp.omni_range = 3
	g.add_child(lamp)
	for i in range(3):
		frame(g,Vector3(12.15,1.8+i*.36,9.2+i*.7),PI*.5,Vector2(.55,.62),i+12)
	var dresser := box(g,"BedroomDresser",Vector3(19.35,.65,16.5),Vector3(.8,1.3,1.8),wood,true)
	for i in range(4):
		child(g,dresser,Vector3(-.42,-.46+i*.3,0),Vector3(.03,.26,1.66),wood)
		child(g,dresser,Vector3(-.45,-.46+i*.3,0),Vector3(.04,.04,.25),g.dark_material)
	box(g,"GearBench",Vector3(18.9,.4,22.8),Vector3(1.4,.8,1.2),wood,true)
	for i in range(5):
		box(g,"Coats",Vector3(19.65,1.45,19.7+i*.55),Vector3(.25,1.05,.43),Materials.surface("fabric",Color.from_hsv(.53+i*.06,.38,.45),.98))
	window(g,Vector3(17,1.6,23.85),PI,2.6,green,g.white_material)

static func services(g: Node3D, wood: Material, trim: Material) -> void:
	var tile := Materials.surface("tile",Color("d4d8d3"),.72)
	box(g,"BathroomTile",Vector3(22.5,.025,12),Vector3(6.8,.03,7.8),tile)
	# Laundry stays in a hallway nook, rather than adding a room absent from the sketch.
	box(g,"LaundryFloor",Vector3(22.3,.025,1.4),Vector3(5.7,.03,2.5),g._material(Color("88837e"),.92))
	for x in [20.4,22.2]:
		var machine := box(g,"LaundryMachine",Vector3(x,.56,1.15),Vector3(1.25,1.12,1.3),trim,true)
		child(g,machine,Vector3(0,.67,.44),Vector3(1.25,.3,.14),trim)
		for dx in [-.35,0,.35]:
			child(g,machine,Vector3(dx,.7,.53),Vector3(.12,.12,.04),g.dark_material)
		child(g,machine,Vector3(0,.58,-.05),Vector3(.85,.035,.85),g.dark_material)
		child(g,machine,Vector3(0,.6,-.05),Vector3(.66,.02,.66),g._material(Color("819a9b"),.4))
	# Open raised washer lid, seen in the photo.
	box(g,"RaisedWasherLid",Vector3(22.2,1.64,.63),Vector3(1.1,1.0,.06),trim)
	var shelf := box(g,"LaundryShelf",Vector3(25.2,1.5,1.6),Vector3(.7,2.8,1.7),wood,true)
	for y in [-.9,-.2,.5]:
		child(g,shelf,Vector3(0,y,0),Vector3(.8,.07,1.8),trim)
		for i in range(3):
			child(g,shelf,Vector3(0,y+.13,-.5+i*.5),Vector3(.6,.21,.4),g._material(Color("9cafac").lightened(i*.07),.95))
	var tub := box(g,"Bathtub",Vector3(19.7,.36,12.8),Vector3(1.2,.72,3.0),trim,true)
	child(g,tub,Vector3(0,.37,0),Vector3(.93,.025,2.65),g._material(Color("91afb4"),.3))
	box(g,"ShowerRail",Vector3(20.3,2.35,12.8),Vector3(.04,.04,3.2),g.white_material)
	box(g,"ShowerCurtain",Vector3(20.29,1.5,13.75),Vector3(.06,1.7,.9),Materials.surface("fabric",Color("a15567"),.95))
	box(g,"BathMat",Vector3(21.15,.055,12.2),Vector3(.95,.035,1.5),Materials.surface("fabric",Color("2e4a65"),.96))
	box(g,"Vanity",Vector3(25.3,.46,10),Vector3(.85,.92,1.25),wood,true)
	box(g,"VanityBasin",Vector3(25.3,.96,10),Vector3(.88,.08,1.27),trim)
	box(g,"BathMirror",Vector3(25.84,1.8,10),Vector3(.035,1.1,1),g._material(Color("92aaa9"),.12))
	for data in [[24.8,14.8,0],[22.7,14.8,0],[20.6,14.8,0]]:
		g._create_toilet(g.get_toilets().size()+1,Vector3(data[0]/2,0,data[1]/2),data[2])
	for x in [21.65,23.75]:
		box(g,"BonusLooPartition",Vector3(x,.78,14.9),Vector3(.10,1.56,2.2),trim,true)
	for x in [20.8,22.65]:
		Polish.label(g,"BONUS LOO",Vector3(x,2.3,15.85),PI,28,Color("52766d"),.006)
	Polish.label(g,"LAUNDRY",Vector3(21.3,2.78,.14),0,32,Color("685642"),.006)
	Polish.label(g,"BATH",Vector3(22.5,2.78,7.86),PI,32,Color("685642"),.006)
