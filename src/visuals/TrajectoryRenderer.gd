extends MeshInstance3D
class_name TrajectoryRenderer

var prediction_steps: int = 720
var prediction_delta: float = 8.0
var max_prediction_time: float = 12000.0
var line_material: StandardMaterial3D

func _ready() -> void:
	name = "TrajectoryRenderer"
	line_material = StandardMaterial3D.new()
	line_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	line_material.albedo_color = Color(0.35, 0.85, 1.0, 0.78)
	line_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material_override = line_material

func draw_prediction(ship: Spacecraft, bodies: Array[CelestialBody], gravity_system: GravitySystem, time_scale: float) -> void:
	var immediate: ImmediateMesh = ImmediateMesh.new()
	immediate.surface_begin(Mesh.PRIMITIVE_LINE_STRIP)
	var position: Vector3 = ship.global_position
	var velocity: Vector3 = ship.velocity
	var delta: float = min(prediction_delta * max(time_scale, 1.0), max_prediction_time / float(prediction_steps))
	for i in range(prediction_steps):
		immediate.surface_add_vertex(to_local(position))
		var acceleration: Vector3 = gravity_system.total_gravity_at(position, bodies)
		velocity += acceleration * delta
		position += velocity * delta
		var nearest: CelestialBody = gravity_system.nearest_body(position, bodies)
		if nearest != null and nearest.distance_to_surface(position) <= 0.0:
			break
	immediate.surface_end()
	mesh = immediate
