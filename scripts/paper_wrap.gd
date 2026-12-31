extends Node3D

const DURATION := 5.0
const SLOWED_SPEED := 0.25

var remaining := 0.0


func _ready() -> void:
	hide()
	set_physics_process(false)


func set_remaining(seconds: float) -> void:
	remaining = maxf(seconds, 0.0)
	if remaining > 0.0 and get_child_count() == 0:
		_build_strands()
	visible = remaining > 0.0
	set_physics_process(visible)


func speed_multiplier() -> float:
	return SLOWED_SPEED if remaining > 0.0 else 1.0


func _physics_process(delta: float) -> void:
	remaining -= delta
	if remaining <= 0.0:
		set_remaining(0.0)


func _build_strands() -> void:
	var paper := StandardMaterial3D.new()
	paper.albedo_color = Color("fffaf0")
	paper.roughness = 0.9
	paper.cull_mode = BaseMaterial3D.CULL_DISABLED
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for strand in 6:
		var start_angle := strand * TAU / 6.0
		for section in 9:
			var a := _strand_point(strand, start_angle, section / 9.0)
			var b := _strand_point(strand, start_angle, (section + 1) / 9.0)
			var width := Vector3.UP * 0.057
			for edge in [a, b, a + width, a + width, b, b + width]:
				surface.add_vertex(edge)
	surface.generate_normals()
	var ribbons := MeshInstance3D.new()
	ribbons.mesh = surface.commit()
	ribbons.material_override = paper
	add_child(ribbons)


func _strand_point(strand: int, start_angle: float, progress: float) -> Vector3:
	var angle := start_angle + progress * (2.8 if strand % 2 == 0 else -2.8)
	var height := 1.19 - strand * 0.116 - progress * 0.24
	var radius := 0.28 + 0.10 * pow(progress, 4.0)
	return Vector3(cos(angle) * radius, height + sin(angle * 2.0) * 0.055, sin(angle) * radius)
