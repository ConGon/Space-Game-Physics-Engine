extends Node3D
class_name CelestialBody

var body_name: String = "Body"
var mass: float = 1.0
var radius: float = 100.0
var velocity: Vector3 = Vector3.ZERO
var atmosphere_radius: float = 0.0
var atmosphere_density: float = 0.0
var atmosphere_scale_height: float = 80.0
var surface_friction: float = 5.0
var rotation_rate: float = 0.0
var is_static: bool = false

var _surface_mesh: MeshInstance3D
var _atmosphere_mesh: MeshInstance3D

func configure(config: Dictionary) -> void:
	body_name = config.get("body_name", body_name)
	name = body_name
	mass = float(config.get("mass", mass))
	radius = float(config.get("radius", radius))
	global_position = config.get("position", Vector3.ZERO)
	velocity = config.get("velocity", Vector3.ZERO)
	atmosphere_radius = float(config.get("atmosphere_radius", 0.0))
	atmosphere_density = float(config.get("atmosphere_density", 0.0))
	atmosphere_scale_height = float(config.get("atmosphere_scale_height", atmosphere_scale_height))
	surface_friction = float(config.get("surface_friction", surface_friction))
	rotation_rate = float(config.get("rotation_rate", rotation_rate))
	is_static = bool(config.get("is_static", false))
	_build_visuals(config.get("color", Color.WHITE))

func update_visual_rotation(delta: float) -> void:
	if rotation_rate != 0.0:
		rotate_y(rotation_rate * delta)

func distance_to_surface(world_position: Vector3) -> float:
	return global_position.distance_to(world_position) - radius

func gravity_direction(world_position: Vector3) -> Vector3:
	return (global_position - world_position).normalized()

func atmosphere_density_at(world_position: Vector3) -> float:
	if atmosphere_radius <= radius or atmosphere_density <= 0.0:
		return 0.0
	var altitude: float = distance_to_surface(world_position)
	if altitude < 0.0 or altitude > atmosphere_radius - radius:
		return 0.0
	return atmosphere_density * exp(-altitude / atmosphere_scale_height)

func _build_visuals(color: Color) -> void:
	_surface_mesh = MeshInstance3D.new()
	_surface_mesh.name = "Surface"
	var sphere: SphereMesh = SphereMesh.new()
	sphere.radius = radius
	sphere.height = radius * 2.0
	sphere.radial_segments = 96
	sphere.rings = 48
	_surface_mesh.mesh = sphere
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.85
	material.metallic = 0.0
	_surface_mesh.material_override = material
	add_child(_surface_mesh)

	if atmosphere_radius > radius:
		_atmosphere_mesh = MeshInstance3D.new()
		_atmosphere_mesh.name = "Atmosphere"
		var atmosphere_sphere: SphereMesh = SphereMesh.new()
		atmosphere_sphere.radius = atmosphere_radius
		atmosphere_sphere.height = atmosphere_radius * 2.0
		atmosphere_sphere.radial_segments = 96
		atmosphere_sphere.rings = 32
		_atmosphere_mesh.mesh = atmosphere_sphere
		var atmosphere_material: StandardMaterial3D = StandardMaterial3D.new()
		atmosphere_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		atmosphere_material.albedo_color = Color(0.28, 0.62, 1.0, 0.13)
		atmosphere_material.emission_enabled = true
		atmosphere_material.emission = Color(0.1, 0.25, 0.5)
		atmosphere_material.emission_energy_multiplier = 0.35
		_atmosphere_mesh.material_override = atmosphere_material
		add_child(_atmosphere_mesh)
