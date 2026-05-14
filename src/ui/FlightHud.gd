extends CanvasLayer
class_name FlightHud

var telemetry_label: Label
var controls_label: Label
var throttle_bar: ProgressBar
var fuel_bar: ProgressBar

func _ready() -> void:
	name = "FlightHud"
	var root: Control = Control.new()
	root.name = "HudRoot"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	var panel: PanelContainer = PanelContainer.new()
	panel.name = "TelemetryPanel"
	panel.position = Vector2(18.0, 18.0)
	panel.custom_minimum_size = Vector2(430.0, 230.0)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(panel)

	var margin: MarginContainer = MarginContainer.new()
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_bottom", 12)
	panel.add_child(margin)

	var stack: VBoxContainer = VBoxContainer.new()
	stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_theme_constant_override("separation", 8)
	margin.add_child(stack)

	telemetry_label = Label.new()
	telemetry_label.name = "Telemetry"
	telemetry_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	telemetry_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(telemetry_label)

	throttle_bar = ProgressBar.new()
	throttle_bar.name = "Throttle"
	throttle_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	throttle_bar.max_value = 100.0
	throttle_bar.show_percentage = true
	stack.add_child(throttle_bar)

	fuel_bar = ProgressBar.new()
	fuel_bar.name = "Fuel"
	fuel_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fuel_bar.max_value = 100.0
	fuel_bar.show_percentage = true
	stack.add_child(fuel_bar)

	controls_label = Label.new()
	controls_label.name = "Controls"
	controls_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	controls_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	controls_label.text = "W/S pitch  A/D yaw  Q/E roll  Up/Down throttle  Z full  X cut  B prograde assist  V time  T path  R reset  RMB drag camera  Wheel zoom"
	stack.add_child(controls_label)

func update_from_simulation(ship: Spacecraft, bodies: Array[CelestialBody], time_scale: float, substeps: int, gravity_system: GravitySystem) -> void:
	var nearest: CelestialBody = gravity_system.nearest_body(ship.global_position, bodies)
	var altitude: float = 0.0
	var orbital_speed: float = 0.0
	var target_name: String = "None"
	if nearest != null:
		altitude = nearest.distance_to_surface(ship.global_position)
		target_name = nearest.body_name
		orbital_speed = gravity_system.orbital_speed(nearest, altitude)

	var speed: float = ship.velocity.length()
	var g_load: float = gravity_system.last_gravity_acceleration.length() / 9.81
	var drag: float = gravity_system.last_drag_acceleration.length()
	var thrust: float = gravity_system.last_thrust_acceleration.length()
	var apoapsis_hint: String = "climb"
	if nearest != null and ship.velocity.dot((ship.global_position - nearest.global_position).normalized()) < -0.1:
		apoapsis_hint = "descent"

	telemetry_label.text = (
		"Nearest: %s\nState: %s | Time: %.0fx | Substeps: %d\nAltitude: %.1f m | Speed: %.1f m/s | Orbit target: %.1f m/s\nGravity: %.2f g | Thrust accel: %.2f | Drag accel: %.2f | Q: %.1f\nVelocity trend: %s"
		% [target_name, ship.flight_state, time_scale, substeps, altitude, speed, orbital_speed, g_load, thrust, drag, gravity_system.last_dynamic_pressure, apoapsis_hint]
	)
	throttle_bar.value = ship.throttle * 100.0
	fuel_bar.value = (ship.fuel_mass / ship.max_fuel_mass) * 100.0
