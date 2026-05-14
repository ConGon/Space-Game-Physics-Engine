extends Node3D
class_name Spacecraft

var dry_mass: float = 18.0
var max_fuel_mass: float = 80.0
var fuel_mass: float = 80.0
var main_thrust: float = 1850.0
var specific_impulse: float = 285.0
var collision_radius: float = 5.0
var drag_area: float = 4.5
var drag_coefficient: float = 0.34
var throttle: float = 0.0
var velocity: Vector3 = Vector3.ZERO
var angular_speed: float = 1.45
var flight_state: String = "Launch"
var stability_assist_strength: float = 1.8

var mass: float:
	get:
		return dry_mass + fuel_mass

var thrust_direction: Vector3:
	get:
		return global_transform.basis.y.normalized()

func _ready() -> void:
	_build_visuals()

func update_pilot(delta: float) -> void:
	if Input.is_action_pressed("throttle_up"):
		throttle = clamp(throttle + delta * 0.65, 0.0, 1.0)
	if Input.is_action_pressed("throttle_down"):
		throttle = clamp(throttle - delta * 0.9, 0.0, 1.0)
	if Input.is_action_just_pressed("cut_throttle"):
		throttle = 0.0
	if Input.is_action_just_pressed("full_throttle"):
		throttle = 1.0

	var pitch: float = Input.get_action_strength("ship_pitch_down") - Input.get_action_strength("ship_pitch_up")
	var yaw: float = Input.get_action_strength("ship_yaw_right") - Input.get_action_strength("ship_yaw_left")
	var roll: float = Input.get_action_strength("ship_roll_right") - Input.get_action_strength("ship_roll_left")
	rotate_object_local(Vector3.RIGHT, pitch * angular_speed * delta)
	rotate_object_local(Vector3.FORWARD, yaw * angular_speed * delta)
	rotate_object_local(Vector3.UP, -roll * angular_speed * delta)

func consume_thrust(delta: float) -> Vector3:
	if throttle <= 0.0 or fuel_mass <= 0.0:
		return Vector3.ZERO
	var thrust: float = main_thrust * throttle
	var mass_flow: float = thrust / (specific_impulse * 9.81)
	var consumed: float = min(fuel_mass, mass_flow * delta)
	fuel_mass -= consumed
	if consumed <= 0.0:
		return Vector3.ZERO
	var effective_thrust: float = thrust * (consumed / max(mass_flow * delta, 0.0001))
	return thrust_direction * (effective_thrust / mass)

func apply_stability_assist(delta: float) -> void:
	if not Input.is_action_pressed("stability_assist") or velocity.length() <= 0.1:
		return
	var desired: Vector3 = velocity.normalized()
	var current: Vector3 = thrust_direction
	var correction_axis: Vector3 = current.cross(desired)
	var correction_amount: float = correction_axis.length()
	if correction_amount > 0.001:
		rotate(correction_axis.normalized(), correction_amount * stability_assist_strength * delta)

func set_attitude_from_up(up_axis: Vector3) -> void:
	if up_axis.length_squared() <= 0.0001:
		up_axis = Vector3.UP
	up_axis = up_axis.normalized()
	var forward_hint: Vector3 = Vector3.FORWARD
	if abs(up_axis.dot(forward_hint)) > 0.92:
		forward_hint = Vector3.RIGHT
	var right: Vector3 = forward_hint.cross(up_axis).normalized()
	var forward: Vector3 = up_axis.cross(right).normalized()
	global_transform = Transform3D(Basis(right, up_axis, forward).orthonormalized(), global_position)

func _build_visuals() -> void:
	var body: MeshInstance3D = MeshInstance3D.new()
	body.name = "Hull"
	var hull_mesh: CylinderMesh = CylinderMesh.new()
	hull_mesh.top_radius = 2.0
	hull_mesh.bottom_radius = 2.8
	hull_mesh.height = 11.0
	hull_mesh.radial_segments = 32
	body.mesh = hull_mesh
	var hull_material: StandardMaterial3D = StandardMaterial3D.new()
	hull_material.albedo_color = Color(0.88, 0.9, 0.92)
	hull_material.metallic = 0.15
	hull_material.roughness = 0.35
	body.material_override = hull_material
	add_child(body)

	var nose: MeshInstance3D = MeshInstance3D.new()
	nose.name = "NoseCone"
	nose.position.y = 6.5
	var nose_mesh: CylinderMesh = CylinderMesh.new()
	nose_mesh.top_radius = 0.0
	nose_mesh.bottom_radius = 2.0
	nose_mesh.height = 3.0
	nose_mesh.radial_segments = 32
	nose.mesh = nose_mesh
	nose.material_override = hull_material
	add_child(nose)

	var engine: MeshInstance3D = MeshInstance3D.new()
	engine.name = "EngineBell"
	engine.position.y = -6.4
	var engine_mesh: CylinderMesh = CylinderMesh.new()
	engine_mesh.top_radius = 1.6
	engine_mesh.bottom_radius = 2.6
	engine_mesh.height = 1.8
	engine_mesh.radial_segments = 32
	engine.mesh = engine_mesh
	var engine_material: StandardMaterial3D = StandardMaterial3D.new()
	engine_material.albedo_color = Color(0.08, 0.085, 0.095)
	engine_material.metallic = 0.6
	engine_material.roughness = 0.28
	engine.material_override = engine_material
	add_child(engine)

	var flame: OmniLight3D = OmniLight3D.new()
	flame.name = "EngineGlow"
	flame.position.y = -8.0
	flame.light_color = Color(0.4, 0.75, 1.0)
	flame.light_energy = 0.65
	flame.omni_range = 16.0
	add_child(flame)
