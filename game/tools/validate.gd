extends SceneTree
## Scene validator — loads and instantiates all .tscn files to check for errors.
##
## Usage:
##   godot --headless -s res://tools/validate.gd


func _init() -> void:
	print("=== Scene Validator ===")

	var scenes := _find_scenes("res://scenes")
	if scenes.is_empty():
		print("No .tscn files found in res://scenes/")
		quit(1)
		return

	var passed := 0
	var failed := 0

	for scene_path in scenes:
		var result := _validate_scene(scene_path)
		if result:
			passed += 1
		else:
			failed += 1

	print("")
	print("=== Results: %d passed, %d failed (of %d) ===" % [passed, failed, scenes.size()])

	if failed > 0:
		quit(1)
	else:
		quit()


func _find_scenes(path: String) -> Array[String]:
	var result: Array[String] = []
	var dir := DirAccess.open(path)
	if dir == null:
		return result

	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		var full_path := path + "/" + file_name
		if dir.current_is_dir():
			result.append_array(_find_scenes(full_path))
		elif file_name.ends_with(".tscn"):
			result.append(full_path)
		file_name = dir.get_next()
	dir.list_dir_end()

	return result


func _validate_scene(path: String) -> bool:
	# Load
	var scene: Resource = load(path)
	if scene == null:
		print("[FAIL] %s — could not load" % path)
		return false

	# Instantiate
	var instance: Node = (scene as PackedScene).instantiate()
	if instance == null:
		print("[FAIL] %s — could not instantiate" % path)
		return false

	# Check script if attached
	var script: Variant = instance.get_script()
	var script_info := ""
	if script != null:
		script_info = " (script: %s)" % script.resource_path

	print("[PASS] %s%s" % [path, script_info])

	# Clean up
	instance.queue_free()
	return true
