extends Node3D

const CelestialBodyScript: GDScript = preload("res://src/simulation/CelestialBody.gd")
const SpacecraftScript: GDScript = preload("res://src/simulation/Spacecraft.gd")
const GravitySystemScript: GDScript = preload("res://src/simulation/GravitySystem.gd")
const OrbitalCameraScript: GDScript = preload("res://src/camera/OrbitalCamera.gd")
const FlightHudScript: GDScript = preload("res://src/ui/FlightHud.gd")
const TrajectoryRendererScript: GDScript = preload("res://src/visuals/TrajectoryRenderer.gd")

var gravity_system: GravitySystem = GravitySystemScript.new()
var celestial_bodies: Array[CelestialBody] = []
var spacecraft: Spacecraft
var orbital_camera: OrbitalCamera
var flight_hud: FlightHud
var trajectory_renderer: TrajectoryRenderer

var time_scales: Array[float] = [1.0, 2.0, 5.0, 10.0, 25.0, 50.0, 100.0]
var time_scale_index: int = 0
var substeps: int = 6
var show_trajectory: bool = true
var trajectory_refresh_timer: float = 0.0

func _ready() -> void:
	_setup_rendering()
	_spawn_system()
	_spawn_spacecraft()
	_spawn_camera()
	_spawn_hud()
	_spawn_trajectory()

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("cycle_time_scale"):
		time_scale_index = (time_scale_index + 1) % time_scales.size()
	if Input.is_action_just_pressed("toggle_trajectory"):
		show_trajectory = not show_trajectory
		trajectory_renderer.visible = show_trajectory
	if Input.is_action_just_pressed("reset_flight"):
		_reset_spacecraft()

	spacecraft.update_pilot(delta)

	var scaled_delta: float = delta * time_scales[time_scale_index]
	var step_delta: float = scaled_delta / float(substeps)
	for i in range(substeps):
		gravity_system.step_celestial_bodies(celestial_bodies, step_delta)
		gravity_system.step_spacecraft(spacecraft, celestial_bodies, step_delta)

	for body in celestial_bodies:
		body.update_visual_rotation(scaled_delta)

	trajectory_refresh_timer -= delta
	if trajectory_refresh_timer <= 0.0:
		trajectory_refresh_timer = 0.15
		if show_trajectory:
			trajectory_renderer.draw_prediction(spacecraft, celestial_bodies, gravity_system, time_scales[time_scale_index])

	flight_hud.update_from_simulation(spacecraft, celestial_bodies, time_scales[time_scale_index], substeps, gravity_system)

func _setup_rendering() -> void:
	var environment: WorldEnvironment = WorldEnvironment.new()
	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.006, 0.008, 0.016)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.08, 0.09, 0.13)
	env.ambient_light_energy = 0.6
	environment.environment = env
	add_child(environment)

	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.name = "SystemKeyLight"
	sun.light_energy = 2.2
	sun.rotation_degrees = Vector3(-35.0, -40.0, 0.0)
	add_child(sun)

	var stars: MultiMeshInstance3D = MultiMeshInstance3D.new()
	stars.name = "ProceduralStarfield"
	var star_mesh: SphereMesh = SphereMesh.new()
	star_mesh.radius = 8.0
	star_mesh.height = 16.0
	var star_material: StandardMaterial3D = StandardMaterial3D.new()
	star_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	star_material.albedo_color = Color(0.9, 0.95, 1.0)
	star_mesh.material = star_material
	var multi: MultiMesh = MultiMesh.new()
	multi.mesh = star_mesh
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.instance_count = 420
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	for i in range(multi.instance_count):
		rng.seed = i * 7919 + 13
		var direction: Vector3 = Vector3(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0)).normalized()
		if direction.length_squared() <= 0.0001:
			direction = Vector3.UP
		var position: Vector3 = direction * rng.randf_range(90000.0, 160000.0)
		var scale: float = rng.randf_range(0.8, 3.2)
		multi.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * scale), position))
	stars.multimesh = multi
	add_child(stars)

func _spawn_system() -> void:
	celestial_bodies.clear()
	var configs: Array[Dictionary] = [
		{
			"body_name": "Astra",
			"mass": 600000000000.0,
			"radius": 6000.0,
			"position": Vector3.ZERO,
			"velocity": Vector3.ZERO,
			"color": Color(0.15, 0.42, 0.9),
			"atmosphere_radius": 6800.0,
			"atmosphere_density": 1.25,
			"atmosphere_scale_height": 520.0,
			"surface_friction": 4.5,
			"rotation_rate": 0.0015,
			"is_static": true
		},
		{
			"body_name": "Minoa",
			"mass": 18000000000.0,
			"radius": 1100.0,
			"position": Vector3(27000.0, 0.0, 0.0),
			"velocity": Vector3(0.0, 0.0, 100.0),
			"color": Color(0.68, 0.66, 0.6),
			"surface_friction": 6.0,
			"rotation_rate": 0.001
		},
		{
			"body_name": "Kharon",
			"mass": 9000000000.0,
			"radius": 760.0,
			"position": Vector3(-44000.0, 2800.0, 12000.0),
			"velocity": Vector3(-8.0, 0.0, -78.0),
			"color": Color(0.78, 0.38, 0.18),
			"surface_friction": 7.0,
			"rotation_rate": 0.0012
		}
	]

	for config in configs:
		var body: CelestialBody = CelestialBodyScript.new()
		add_child(body)
		body.configure(config)
		celestial_bodies.append(body)

func _spawn_spacecraft() -> void:
	spacecraft = SpacecraftScript.new()
	add_child(spacecraft)
	_reset_spacecraft()

func _reset_spacecraft() -> void:
	if celestial_bodies.is_empty() or spacecraft == null:
		return
	var home: CelestialBody = celestial_bodies[0]
	var launch_axis: Vector3 = Vector3(0.0, 1.0, 0.0)
	spacecraft.global_position = home.global_position + launch_axis * (home.radius + 45.0)
	spacecraft.velocity = home.velocity + Vector3(0.0, 0.0, 215.0)
	spacecraft.fuel_mass = spacecraft.max_fuel_mass
	spacecraft.throttle = 0.0
	spacecraft.flight_state = "Launch"
	spacecraft.set_attitude_from_up(launch_axis)

func _spawn_camera() -> void:
	orbital_camera = OrbitalCameraScript.new()
	add_child(orbital_camera)
	orbital_camera.target = spacecraft
	orbital_camera.current_distance = 950.0

func _spawn_hud() -> void:
	flight_hud = FlightHudScript.new()
	add_child(flight_hud)

func _spawn_trajectory() -> void:
	trajectory_renderer = TrajectoryRendererScript.new()
	add_child(trajectory_renderer)
	trajectory_renderer.visible = show_trajectory
