extends Node3D

const EFFECT_GROUP := "singleplayer_round_effects"
const CEILING_LAYER := 8
const BLAST_RADIUS := 2.6
const GRAVITY := Vector3.DOWN * 13.5
const FLIGHT_LIMIT := 2.0

var game: Node3D
var grenade_id: int
var velocity: Vector3
var remaining := FLIGHT_LIMIT
var roll: Node3D
var sweep: ShapeCast3D


static func launch_velocity(aim: Vector3) -> Vector3:
	# A level throw clears furniture without lobbing into low door headers.
	var horizontal := Vector3(aim.x, 0.0, aim.z)
	return horizontal * 11.0 + Vector3.UP * clampf(aim.y * 11.0 + 2.4, -9.0, 3.3)


func setup(world: Node3D, id: int, origin: Vector3, launch: Vector3, thrower: CollisionObject3D) -> void:
	game = world
	grenade_id = id
	velocity = launch
	name = "PaperGrenade_%d" % id
	game.add_child(self)
	global_position = origin
	add_to_group(EFFECT_GROUP)
	_build_roll()
	# Clients render the same arc. Only the host tests hits and applies status.
	if thrower:
		sweep = ShapeCast3D.new()
		var sphere := SphereShape3D.new()
		sphere.radius = 0.13
		sweep.shape = sphere
		sweep.collision_mask = 3 | CEILING_LAYER
		sweep.add_exception(thrower)
		sweep.enabled = false
		add_child(sweep)


func _physics_process(delta: float) -> void:
	var just_launched := remaining == FLIGHT_LIMIT
	remaining -= delta
	if game.round_over or remaining <= 0.0:
		queue_free()
		return
	var travel := velocity * delta + GRAVITY * (0.5 * delta * delta)
	if sweep:
		if just_launched:
			sweep.target_position = Vector3.ZERO
			sweep.force_shapecast_update()
			if sweep.is_colliding():
				_burst(global_position)
				return
		sweep.target_position = travel
		sweep.force_shapecast_update()
		if sweep.is_colliding():
			var center := global_position + travel * sweep.get_closest_collision_safe_fraction()
			_burst(center)
			return
	global_position += travel
	velocity += GRAVITY * delta
	roll.rotate_x(delta * 12.0)
	roll.rotate_z(delta * 7.0)


func _burst(center: Vector3) -> void:
	set_physics_process(false)
	game.burst_paper_grenade(grenade_id, center)
	queue_free()


func _build_roll() -> void:
	roll = Node3D.new()
	add_child(roll)
	_add_cylinder(0.106, 0.19, Color("fff9ee"))
	_add_cylinder(0.049, 0.192, Color("ab8664"))
	_add_cylinder(0.035, 0.194, Color("534236"))
	var loose_end := MeshInstance3D.new()
	var flap := BoxMesh.new()
	flap.size = Vector3(0.13, 0.172, 0.007)
	loose_end.mesh = flap
	loose_end.material_override = _material(Color.WHITE)
	loose_end.position = Vector3(0.058, 0.0, 0.105)
	loose_end.rotation.y = -0.17
	roll.add_child(loose_end)


func _add_cylinder(radius: float, height: float, color: Color) -> void:
	var part := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = radius
	cylinder.bottom_radius = radius
	cylinder.height = height
	part.mesh = cylinder
	part.material_override = _material(color)
	roll.add_child(part)


static func show_cloud(world: Node3D, center: Vector3) -> void:
	var cloud := Node3D.new()
	world.add_child(cloud)
	cloud.global_position = center
	cloud.add_to_group(EFFECT_GROUP)
	var sphere := SphereMesh.new()
	sphere.radial_segments = 12
	sphere.rings = 6
	var tween := cloud.create_tween().set_parallel(true)
	for index in 12:
		var angle := index * TAU / 12.0
		var direction := Vector3(cos(angle), randf_range(-0.15, 0.55), sin(angle))
		var puff := MeshInstance3D.new()
		puff.mesh = sphere
		puff.position = direction * 0.12
		puff.scale = Vector3.ONE * randf_range(0.25, 0.55)
		puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var material := _material(Color(1.0, 1.0, 1.0, 0.62))
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		puff.material_override = material
		cloud.add_child(puff)
		tween.tween_property(puff, "position", direction * randf_range(0.55, 1.35), 0.55).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tween.tween_property(puff, "scale", Vector3.ONE * randf_range(0.75, 1.4), 0.55)
		tween.tween_property(material, "albedo_color:a", 0.0, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(cloud.queue_free)


static func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.92
	return material
