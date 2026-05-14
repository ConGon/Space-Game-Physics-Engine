extends Control
class_name MainMenu

const GAME_SCENE_PATH: String = "res://src/main/SpaceGame.tscn"
const CONFIG_PATH: String = "user://graphics_settings.cfg"

var resolution_options: Array[Vector2i] = [
	Vector2i(1280, 720),
	Vector2i(1600, 900),
	Vector2i(1920, 1080),
	Vector2i(2560, 1440)
]
var quality_names: Array[String] = ["Low", "Medium", "High", "Ultra"]
var msaa_names: Array[String] = ["Off", "2x", "4x", "8x"]
var window_mode_names: Array[String] = ["Windowed", "Borderless", "Fullscreen"]

var settings: Dictionary = {
	"resolution_index": 2,
	"window_mode_index": 0,
	"vsync_enabled": true,
	"quality_index": 2,
	"msaa_index": 1,
	"render_scale": 1.0,
	"shadows_enabled": true,
	"bloom_enabled": true
}

var screen_host: Control
var main_screen: Control
var settings_screen: Control
var controls_screen: Control
var credits_screen: Control
var resolution_option: OptionButton
var window_mode_option: OptionButton
var quality_option: OptionButton
var msaa_option: OptionButton
var vsync_check: CheckBox
var shadows_check: CheckBox
var bloom_check: CheckBox
var render_scale_slider: HSlider
var render_scale_value: Label

func _ready() -> void:
	name = "MainMenu"
	_load_settings()
	_apply_settings(false)
	_build_menu()
	_show_screen(main_screen)

func _build_menu() -> void:
	var background: ColorRect = ColorRect.new()
	background.name = "Background"
	background.color = Color(0.012, 0.016, 0.026)
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var starfield: MultiMeshInstance2D = _build_starfield()
	add_child(starfield)

	var shade: ColorRect = ColorRect.new()
	shade.name = "Shade"
	shade.color = Color(0.0, 0.0, 0.0, 0.28)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(shade)

	var layout: MarginContainer = MarginContainer.new()
	layout.name = "Layout"
	layout.set_anchors_preset(Control.PRESET_FULL_RECT)
	layout.add_theme_constant_override("margin_left", 72)
	layout.add_theme_constant_override("margin_top", 56)
	layout.add_theme_constant_override("margin_right", 72)
	layout.add_theme_constant_override("margin_bottom", 48)
	add_child(layout)

	var columns: HBoxContainer = HBoxContainer.new()
	columns.add_theme_constant_override("separation", 56)
	layout.add_child(columns)

	var left: VBoxContainer = VBoxContainer.new()
	left.custom_minimum_size = Vector2(430.0, 0.0)
	left.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation", 22)
	columns.add_child(left)

	var title: Label = Label.new()
	title.text = "Astra Flight Program"
	title.add_theme_font_size_override("font_size", 42)
	left.add_child(title)

	var subtitle: Label = Label.new()
	subtitle.text = "Orbital launch, atmospheric flight, and multi-body gravity simulation"
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle.add_theme_font_size_override("font_size", 17)
	left.add_child(subtitle)

	var button_stack: VBoxContainer = VBoxContainer.new()
	button_stack.add_theme_constant_override("separation", 10)
	left.add_child(button_stack)

	button_stack.add_child(_make_menu_button("New Flight", _on_new_flight_pressed))
	var continue_button: Button = _make_menu_button("Continue", _on_continue_pressed)
	continue_button.disabled = true
	button_stack.add_child(continue_button)
	button_stack.add_child(_make_menu_button("Settings", _on_settings_pressed))
	button_stack.add_child(_make_menu_button("Controls", _on_controls_pressed))
	button_stack.add_child(_make_menu_button("Credits", _on_credits_pressed))
	button_stack.add_child(_make_menu_button("Quit", _on_quit_pressed))

	var version: Label = Label.new()
	version.text = "Prototype build | Godot 4.6"
	version.modulate = Color(0.68, 0.75, 0.82)
	left.add_child(version)

	screen_host = Control.new()
	screen_host.name = "ScreenHost"
	screen_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	screen_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_child(screen_host)

	main_screen = _build_status_screen()
	settings_screen = _build_settings_screen()
	controls_screen = _build_controls_screen()
	credits_screen = _build_credits_screen()
	screen_host.add_child(main_screen)
	screen_host.add_child(settings_screen)
	screen_host.add_child(controls_screen)
	screen_host.add_child(credits_screen)

func _build_starfield() -> MultiMeshInstance2D:
	var star_mesh: QuadMesh = QuadMesh.new()
	star_mesh.size = Vector2(2.0, 2.0)
	var material: CanvasItemMaterial = CanvasItemMaterial.new()
	star_mesh.material = material
	var multi_mesh: MultiMesh = MultiMesh.new()
	multi_mesh.mesh = star_mesh
	multi_mesh.transform_format = MultiMesh.TRANSFORM_2D
	multi_mesh.instance_count = 180
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 44021
	for i in range(multi_mesh.instance_count):
		var position: Vector2 = Vector2(rng.randf_range(0.0, 1920.0), rng.randf_range(0.0, 1080.0))
		var size: float = rng.randf_range(0.6, 2.8)
		var transform: Transform2D = Transform2D(0.0, position).scaled(Vector2.ONE * size)
		multi_mesh.set_instance_transform_2d(i, transform)
	var stars: MultiMeshInstance2D = MultiMeshInstance2D.new()
	stars.name = "Starfield"
	stars.multimesh = multi_mesh
	stars.modulate = Color(0.78, 0.86, 1.0, 0.85)
	return stars

func _build_status_screen() -> Control:
	var panel: PanelContainer = _make_panel("Mission Readiness")
	var stack: VBoxContainer = _panel_stack(panel)
	stack.add_child(_make_body_label("Launch from Astra, a 6,000-unit Kerbin-scale starting planet with a deep atmosphere, heavier gravity, and moons far enough away to make orbital transfers meaningful."))
	stack.add_child(_make_body_label("The flight scene models thrust, fuel mass, atmospheric drag, dynamic pressure, surface friction, and multi-body gravity."))
	stack.add_child(_make_body_label("Start a new flight to spawn on the launch vector with near-orbital horizontal velocity."))
	return panel

func _build_settings_screen() -> Control:
	var panel: PanelContainer = _make_panel("Graphics Settings")
	var stack: VBoxContainer = _panel_stack(panel)

	resolution_option = _make_option(["1280 x 720", "1600 x 900", "1920 x 1080", "2560 x 1440"], int(settings["resolution_index"]))
	stack.add_child(_setting_row("Resolution", resolution_option))

	window_mode_option = _make_option(window_mode_names, int(settings["window_mode_index"]))
	stack.add_child(_setting_row("Window Mode", window_mode_option))

	quality_option = _make_option(quality_names, int(settings["quality_index"]))
	stack.add_child(_setting_row("Quality Preset", quality_option))

	msaa_option = _make_option(msaa_names, int(settings["msaa_index"]))
	stack.add_child(_setting_row("MSAA", msaa_option))

	vsync_check = _make_check(bool(settings["vsync_enabled"]))
	stack.add_child(_setting_row("VSync", vsync_check))

	shadows_check = _make_check(bool(settings["shadows_enabled"]))
	stack.add_child(_setting_row("Shadows", shadows_check))

	bloom_check = _make_check(bool(settings["bloom_enabled"]))
	stack.add_child(_setting_row("Bloom", bloom_check))

	var scale_row: HBoxContainer = HBoxContainer.new()
	scale_row.add_theme_constant_override("separation", 12)
	var scale_label: Label = _make_setting_label("Render Scale")
	scale_row.add_child(scale_label)
	render_scale_slider = HSlider.new()
	render_scale_slider.min_value = 0.60
	render_scale_slider.max_value = 1.25
	render_scale_slider.step = 0.05
	render_scale_slider.value = float(settings["render_scale"])
	render_scale_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	render_scale_slider.value_changed.connect(_on_render_scale_changed)
	scale_row.add_child(render_scale_slider)
	render_scale_value = Label.new()
	render_scale_value.custom_minimum_size = Vector2(62.0, 0.0)
	render_scale_value.text = "%d%%" % int(round(render_scale_slider.value * 100.0))
	scale_row.add_child(render_scale_value)
	stack.add_child(scale_row)

	var actions: HBoxContainer = HBoxContainer.new()
	actions.add_theme_constant_override("separation", 10)
	actions.add_child(_make_menu_button("Apply", _on_apply_settings_pressed))
	actions.add_child(_make_menu_button("Defaults", _on_defaults_pressed))
	actions.add_child(_make_menu_button("Back", _on_back_pressed))
	stack.add_child(actions)
	return panel

func _build_controls_screen() -> Control:
	var panel: PanelContainer = _make_panel("Controls")
	var stack: VBoxContainer = _panel_stack(panel)
	stack.add_child(_make_body_label("Flight: W/S pitch, A/D yaw, Q/E roll, Up/Down throttle, Z full throttle, X cut throttle."))
	stack.add_child(_make_body_label("Navigation: Right or middle mouse drag rotates the camera. Mouse wheel zooms."))
	stack.add_child(_make_body_label("Simulation: B prograde assist, V time scale, T trajectory, R reset flight."))
	stack.add_child(_make_menu_button("Back", _on_back_pressed))
	return panel

func _build_credits_screen() -> Control:
	var panel: PanelContainer = _make_panel("Credits")
	var stack: VBoxContainer = _panel_stack(panel)
	stack.add_child(_make_body_label("Design goal: a maintainable Godot prototype for learning how professional game menus, settings screens, and spaceflight systems are structured."))
	stack.add_child(_make_body_label("Built with procedural UI, procedural bodies, and custom orbital simulation code."))
	stack.add_child(_make_menu_button("Back", _on_back_pressed))
	return panel

func _make_panel(title_text: String) -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(620.0, 520.0)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_bottom", 24)
	panel.add_child(margin)
	var stack: VBoxContainer = VBoxContainer.new()
	stack.name = "Stack"
	stack.add_theme_constant_override("separation", 16)
	margin.add_child(stack)
	var title: Label = Label.new()
	title.text = title_text
	title.add_theme_font_size_override("font_size", 28)
	stack.add_child(title)
	return panel

func _panel_stack(panel: PanelContainer) -> VBoxContainer:
	var margin: MarginContainer = panel.get_child(0) as MarginContainer
	return margin.get_node("Stack") as VBoxContainer

func _make_menu_button(text: String, callback: Callable) -> Button:
	var button: Button = Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(260.0, 42.0)
	button.focus_mode = Control.FOCUS_ALL
	button.pressed.connect(callback)
	return button

func _make_body_label(text: String) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 16)
	return label

func _make_setting_label(text: String) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.custom_minimum_size = Vector2(150.0, 0.0)
	return label

func _setting_row(label_text: String, control: Control) -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.add_child(_make_setting_label(label_text))
	control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(control)
	return row

func _make_option(items: Array[String], selected_index: int) -> OptionButton:
	var option: OptionButton = OptionButton.new()
	for item in items:
		option.add_item(item)
	option.selected = clamp(selected_index, 0, items.size() - 1)
	return option

func _make_check(enabled: bool) -> CheckBox:
	var check: CheckBox = CheckBox.new()
	check.button_pressed = enabled
	return check

func _show_screen(screen: Control) -> void:
	for child in screen_host.get_children():
		var child_control: Control = child as Control
		if child_control != null:
			child_control.visible = child_control == screen

func _on_new_flight_pressed() -> void:
	get_tree().change_scene_to_file(GAME_SCENE_PATH)

func _on_continue_pressed() -> void:
	pass

func _on_settings_pressed() -> void:
	_show_screen(settings_screen)

func _on_controls_pressed() -> void:
	_show_screen(controls_screen)

func _on_credits_pressed() -> void:
	_show_screen(credits_screen)

func _on_back_pressed() -> void:
	_show_screen(main_screen)

func _on_quit_pressed() -> void:
	get_tree().quit()

func _on_apply_settings_pressed() -> void:
	settings["resolution_index"] = resolution_option.selected
	settings["window_mode_index"] = window_mode_option.selected
	settings["quality_index"] = quality_option.selected
	settings["msaa_index"] = msaa_option.selected
	settings["vsync_enabled"] = vsync_check.button_pressed
	settings["shadows_enabled"] = shadows_check.button_pressed
	settings["bloom_enabled"] = bloom_check.button_pressed
	settings["render_scale"] = render_scale_slider.value
	_apply_settings(true)
	_save_settings()

func _on_defaults_pressed() -> void:
	settings["resolution_index"] = 2
	settings["window_mode_index"] = 0
	settings["quality_index"] = 2
	settings["msaa_index"] = 1
	settings["vsync_enabled"] = true
	settings["shadows_enabled"] = true
	settings["bloom_enabled"] = true
	settings["render_scale"] = 1.0
	resolution_option.selected = int(settings["resolution_index"])
	window_mode_option.selected = int(settings["window_mode_index"])
	quality_option.selected = int(settings["quality_index"])
	msaa_option.selected = int(settings["msaa_index"])
	vsync_check.button_pressed = bool(settings["vsync_enabled"])
	shadows_check.button_pressed = bool(settings["shadows_enabled"])
	bloom_check.button_pressed = bool(settings["bloom_enabled"])
	render_scale_slider.value = float(settings["render_scale"])
	_on_apply_settings_pressed()

func _on_render_scale_changed(value: float) -> void:
	render_scale_value.text = "%d%%" % int(round(value * 100.0))

func _apply_settings(resize_window: bool) -> void:
	var resolution: Vector2i = resolution_options[clamp(int(settings["resolution_index"]), 0, resolution_options.size() - 1)]
	var window_mode_index: int = clamp(int(settings["window_mode_index"]), 0, window_mode_names.size() - 1)
	if resize_window:
		DisplayServer.window_set_size(resolution)
	match window_mode_index:
		0:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)
		1:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)
		2:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if bool(settings["vsync_enabled"]) else DisplayServer.VSYNC_DISABLED)

	var msaa_index: int = clamp(int(settings["msaa_index"]), 0, msaa_names.size() - 1)
	var msaa_value: int = Viewport.MSAA_DISABLED
	if msaa_index == 1:
		msaa_value = Viewport.MSAA_2X
	elif msaa_index == 2:
		msaa_value = Viewport.MSAA_4X
	elif msaa_index == 3:
		msaa_value = Viewport.MSAA_8X
	get_viewport().msaa_3d = msaa_value
	get_viewport().scaling_3d_scale = clamp(float(settings["render_scale"]), 0.6, 1.25)

	var quality_index: int = clamp(int(settings["quality_index"]), 0, quality_names.size() - 1)
	RenderingServer.directional_shadow_atlas_set_size(2048 if bool(settings["shadows_enabled"]) else 0, quality_index >= 2)

func _save_settings() -> void:
	var config: ConfigFile = ConfigFile.new()
	for key in settings.keys():
		config.set_value("graphics", String(key), settings[key])
	config.save(CONFIG_PATH)

func _load_settings() -> void:
	var config: ConfigFile = ConfigFile.new()
	var error: Error = config.load(CONFIG_PATH)
	if error != OK:
		return
	for key in settings.keys():
		if config.has_section_key("graphics", String(key)):
			settings[key] = config.get_value("graphics", String(key), settings[key])
