extends SceneTree

func _init() -> void:
	var menu_scene: PackedScene = load("res://src/ui/MainMenu.tscn")
	assert(menu_scene != null, "Main menu scene failed to load.")
	var menu_instance: Node = menu_scene.instantiate()
	root.add_child(menu_instance)
	await process_frame
	assert(root.get_node_or_null("MainMenu") != null, "MainMenu scene was not added to the tree.")
	menu_instance.queue_free()
	await process_frame

	var flight_scene: PackedScene = load("res://src/main/SpaceGame.tscn")
	assert(flight_scene != null, "Flight scene failed to load.")
	var flight_instance: Node = flight_scene.instantiate()
	root.add_child(flight_instance)
	await process_frame
	for i in range(10):
		await physics_frame
	assert(root.get_node_or_null("SpaceGame") != null, "SpaceGame scene was not added to the tree.")
	quit(0)
