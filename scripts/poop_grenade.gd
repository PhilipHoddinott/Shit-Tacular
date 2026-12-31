extends Node3D
## A swept projectile sticks to the first surface/actor and bursts after a short fuse.
const EFFECT_GROUP := "singleplayer_round_effects"
const RADIUS := 2.6
const FUSE := 2.2
const DAMAGE_FRACTION := .5
var game: Node3D
var grenade_id := 0
var velocity := Vector3.ZERO
var remaining := FUSE
var authority := false
var sweep: ShapeCast3D
var owner_ref: WeakRef
var attached: WeakRef
var attached_point := Vector3.ZERO
var stuck := false
var shot_id := -1
var impact_normal := Vector3.UP

func setup(world: Node3D, id: int, origin: Vector3, launch: Vector3, thrower: CollisionObject3D) -> void:
	game = world
	grenade_id = id
	velocity = launch
	authority = thrower != null
	name = "PoopGrenade_%d" % id
	world.add_child(self)
	global_position = origin
	add_to_group(EFFECT_GROUP)
	var brown := material(Color("754324"))
	for i in range(3):
		var part := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radius = .15-i*.035
		mesh.height = ( .15-i*.035)*1.3
		part.mesh = mesh
		part.position.y = i*.11
		part.material_override = brown
		add_child(part)
	if thrower:
		owner_ref = weakref(thrower)
		shot_id = game.record_player_shot(thrower)
		sweep = ShapeCast3D.new()
		var sphere := SphereShape3D.new()
		sphere.radius = .15
		sweep.shape = sphere
		sweep.collision_mask = 3 | 8
		sweep.add_exception(thrower)
		sweep.enabled = false
		add_child(sweep)

func _physics_process(delta: float) -> void:
	if game.round_over:
		queue_free()
		return
	remaining -= delta
	if authority and remaining <= 0:
		set_physics_process(false)
		game.burst_poop_grenade(self)
		queue_free()
		return
	if not authority and remaining < -5:
		queue_free()
		return
	if stuck:
		if attached and is_instance_valid(attached.get_ref()):
			global_position = attached.get_ref().to_global(attached_point)
		return
	var travel := velocity*delta + Vector3.DOWN*6.75*delta*delta
	if sweep:
		sweep.target_position = travel
		sweep.force_shapecast_update()
		if sweep.is_colliding():
			var p := global_position + travel*sweep.get_closest_collision_safe_fraction()
			var target: Node3D = sweep.get_collider(0) as Node3D
			var normal := sweep.get_collision_normal(0)
			stick(p,normal,target)
			if game.network_match_started:
				game._receive_poop_stick.rpc(game.network_round_id,grenade_id,p,normal,game.get_path_to(target) if target else NodePath())
			return
	global_position += travel
	velocity += Vector3.DOWN*13.5*delta
	rotate_x(delta*7)

func stick(p: Vector3, normal: Vector3, target: Node3D = null) -> void:
	stuck = true
	impact_normal = normal
	velocity = Vector3.ZERO
	global_position = p
	rotation = Vector3.ZERO
	if target:
		attached = weakref(target)
		attached_point = target.to_local(p)
	show_splash(game,p,normal,false)

static func material(color: Color) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	result.roughness = .95
	return result

static func show_throw_puffs(world: Node3D, center: Vector3) -> void:
	var effect := Node3D.new()
	world.add_child(effect)
	effect.global_position = center
	effect.add_to_group(EFFECT_GROUP)
	for i in range(6):
		var puff := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = .05
		sphere.height = .1
		puff.mesh = sphere
		puff.material_override = material(Color("805030"))
		effect.add_child(puff)
		var tween := puff.create_tween().set_parallel(true)
		tween.tween_property(puff,"position",Vector3(sin(i*2.1)*.35,-.3,cos(i*2.1)*.35),.45)
		tween.tween_property(puff,"scale",Vector3.ZERO,.45)
	var cleanup := effect.create_tween()
	cleanup.tween_interval(.5)
	cleanup.tween_callback(effect.queue_free)

static func show_splash(world: Node3D, center: Vector3, normal: Vector3 = Vector3.UP, burst: bool = true) -> void:
	var root := Node3D.new()
	root.name = "BrownSplash"
	world.add_child(root)
	root.add_to_group(EFFECT_GROUP)
	root.global_position = center
	var n := normal.normalized() if normal.length_squared() > .01 else Vector3.UP
	root.quaternion = Quaternion(Vector3.UP,n)
	var mat := material(Color("805030"))
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	for i in range(14 if burst else 7):
		var blob := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radius = .5
		mesh.height = 1.0
		mesh.radial_segments = 12
		mesh.rings = 6
		blob.mesh = mesh
		blob.material_override = mat
		var angle := float(i)*2.4
		var radius := sqrt(float(i))*(.25 if burst else .09)
		blob.position = Vector3(cos(angle)*radius,.035,sin(angle)*radius)
		blob.scale = Vector3(.4,.035,.4) if burst else Vector3(.14,.025,.14)
		root.add_child(blob)
	if burst:
		for i in range(10):
			var puff := MeshInstance3D.new()
			var mesh := SphereMesh.new()
			mesh.radius = .15
			mesh.height = .3
			puff.mesh = mesh
			puff.material_override = mat
			root.add_child(puff)
			var tween := puff.create_tween().set_parallel(true)
			tween.tween_property(puff,"position",Vector3(sin(i*2.1),randf_range(.3,1.4),cos(i*2.1))*1.2,.45)
			tween.tween_property(puff,"scale",Vector3.ZERO,.7)
	var cleanup := root.create_tween()
	cleanup.tween_interval(5.0 if burst else 1.0)
	cleanup.tween_property(mat,"albedo_color:a",0,.5)
	cleanup.tween_callback(root.queue_free)
