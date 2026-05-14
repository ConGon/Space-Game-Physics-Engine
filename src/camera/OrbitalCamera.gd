extends Camera3D
class_name OrbitalCamera

var target: Node3D
var current_distance: float = 950.0
var min_distance: float = 80.0
var max_distance: float = 45000.0
var yaw: float = 0.35
var pitch: float = -0.32
var mouse_sensitivity: float = 0.006
var zoom_step: float = 0.12
var drag_button_down: bool = false

func _ready() -> void:
	name = "OrbitalCamera"
	current = true
	fov = 58.0
	near = 0.5
	far = 220000.0
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mouse_button: InputEventMouseButton = event
		if mouse_button.button_index == MOUSE_BUTTON_RIGHT or mouse_button.button_index == MOUSE_BUTTON_MIDDLE:
			drag_button_down = mouse_button.pressed
			get_viewport().set_input_as_handled()
		elif mouse_button.pressed and mouse_button.button_index == MOUSE_BUTTON_WHEEL_UP:
			current_distance = max(min_distance, current_distance * (1.0 - zoom_step))
			get_viewport().set_input_as_handled()
		elif mouse_button.pressed and mouse_button.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			current_distance = min(max_distance, current_distance * (1.0 + zoom_step))
			get_viewport().set_input_as_handled()

	if event is InputEventMouseMotion and drag_button_down:
		var mouse_motion: InputEventMouseMotion = event
		yaw -= mouse_motion.relative.x * mouse_sensitivity
		pitch = clamp(pitch - mouse_motion.relative.y * mouse_sensitivity, -1.35, 0.2)
		get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	if target == null:
		return
	var orbit: Basis = Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch)
	var desired_position: Vector3 = target.global_position + orbit * Vector3(0.0, 0.0, current_distance)
	global_position = global_position.lerp(desired_position, 1.0 - exp(-8.0 * delta))
	look_at(target.global_position, Vector3.UP)
