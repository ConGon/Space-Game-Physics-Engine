extends RefCounted
class_name GravitySystem

const GRAVITATIONAL_CONSTANT: float = 0.00045
const MAX_GRAVITY_ACCELERATION: float = 140.0
const VACUUM_EPSILON: float = 0.0001

var enable_mutual_body_gravity: bool = true
var last_gravity_acceleration: Vector3 = Vector3.ZERO
var last_drag_acceleration: Vector3 = Vector3.ZERO
var last_thrust_acceleration: Vector3 = Vector3.ZERO
var last_nearest_body_name: String = ""
var last_altitude: float = 0.0
var last_dynamic_pressure: float = 0.0

func step_celestial_bodies(bodies: Array[CelestialBody], delta: float) -> void:
	if not enable_mutual_body_gravity:
		for body in bodies:
			if not body.is_static:
				body.global_position += body.velocity * delta
		return

	var accelerations: Array[Vector3] = []
	for i in range(bodies.size()):
		accelerations.append(Vector3.ZERO)

	for i in range(bodies.size()):
		var body_a: CelestialBody = bodies[i]
		if body_a.is_static:
			continue
		for j in range(bodies.size()):
			if i == j:
				continue
			var body_b: CelestialBody = bodies[j]
			accelerations[i] += gravity_from_body(body_a.global_position, body_b)

	for i in range(bodies.size()):
		var body: CelestialBody = bodies[i]
		if body.is_static:
			continue
		body.velocity += accelerations[i] * delta
		body.global_position += body.velocity * delta

func step_spacecraft(ship: Spacecraft, bodies: Array[CelestialBody], delta: float) -> void:
	ship.apply_stability_assist(delta)
	last_gravity_acceleration = total_gravity_at(ship.global_position, bodies)
	last_thrust_acceleration = ship.consume_thrust(delta)
	last_drag_acceleration = atmospheric_drag(ship, bodies)

	var acceleration: Vector3 = last_gravity_acceleration + last_thrust_acceleration + last_drag_acceleration
	ship.velocity += acceleration * delta
	ship.global_position += ship.velocity * delta
	_resolve_surface_contact(ship, bodies, delta)

func total_gravity_at(position: Vector3, bodies: Array[CelestialBody]) -> Vector3:
	var acceleration: Vector3 = Vector3.ZERO
	for body in bodies:
		acceleration += gravity_from_body(position, body)
	return acceleration

func gravity_from_body(position: Vector3, body: CelestialBody) -> Vector3:
	var offset: Vector3 = body.global_position - position
	var distance_squared: float = max(offset.length_squared(), body.radius * body.radius * 0.2)
	var acceleration: float = GRAVITATIONAL_CONSTANT * body.mass / distance_squared
	acceleration = min(acceleration, MAX_GRAVITY_ACCELERATION)
	return offset.normalized() * acceleration

func atmospheric_drag(ship: Spacecraft, bodies: Array[CelestialBody]) -> Vector3:
	var nearest: CelestialBody = nearest_body(ship.global_position, bodies)
	if nearest == null:
		return Vector3.ZERO
	var density: float = nearest.atmosphere_density_at(ship.global_position)
	if density <= 0.0:
		last_dynamic_pressure = 0.0
		return Vector3.ZERO
	var relative_velocity: Vector3 = ship.velocity - nearest.velocity
	var speed: float = relative_velocity.length()
	if speed <= VACUUM_EPSILON:
		last_dynamic_pressure = 0.0
		return Vector3.ZERO
	last_dynamic_pressure = 0.5 * density * speed * speed
	var drag_force: float = last_dynamic_pressure * ship.drag_coefficient * ship.drag_area
	return -relative_velocity.normalized() * (drag_force / ship.mass)

func nearest_body(position: Vector3, bodies: Array[CelestialBody]) -> CelestialBody:
	var best: CelestialBody = null
	var best_distance: float = INF
	for body in bodies:
		var distance: float = body.global_position.distance_to(position)
		if distance < best_distance:
			best_distance = distance
			best = body
	if best != null:
		last_nearest_body_name = best.body_name
		last_altitude = best.distance_to_surface(position)
	return best

func _resolve_surface_contact(ship: Spacecraft, bodies: Array[CelestialBody], delta: float) -> void:
	for body in bodies:
		var from_body: Vector3 = ship.global_position - body.global_position
		var distance: float = from_body.length()
		var minimum_distance: float = body.radius + ship.collision_radius
		if distance >= minimum_distance:
			continue

		var normal: Vector3 = from_body.normalized()
		if normal.length_squared() <= 0.0:
			normal = Vector3.UP
		ship.global_position = body.global_position + normal * minimum_distance

		var relative_velocity: Vector3 = ship.velocity - body.velocity
		var normal_speed: float = relative_velocity.dot(normal)
		var tangential_velocity: Vector3 = relative_velocity - normal * normal_speed
		if normal_speed < 0.0:
			relative_velocity -= normal * normal_speed
			if abs(normal_speed) > 18.0:
				relative_velocity += normal * (-normal_speed * 0.18)
				ship.flight_state = "Hard impact"
			else:
				ship.flight_state = "Landed"

		var friction_factor: float = clamp(body.surface_friction * delta, 0.0, 1.0)
		relative_velocity -= tangential_velocity * friction_factor
		ship.velocity = body.velocity + relative_velocity
		if ship.throttle > 0.02 and normal.dot(ship.thrust_direction) > 0.4:
			ship.flight_state = "Launch"

func orbital_speed(body: CelestialBody, altitude: float) -> float:
	var radius: float = body.radius + max(altitude, 0.0)
	return sqrt(GRAVITATIONAL_CONSTANT * body.mass / max(radius, 1.0))
