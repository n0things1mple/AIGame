extends SceneTree
## Scaffold tool — generates scene + script + test files from templates.
##
## Usage:
##   godot --headless -s res://tools/scaffold.gd -- <type> <name>
##
## Types:
##   node2d, characterbody2d, area2d, rigidbody2d, staticbody2d, control
##
## Example:
##   godot --headless -s res://tools/scaffold.gd -- characterbody2d enemy
##   → scenes/enemy/enemy.tscn
##   → scripts/enemy.gd
##   → tests/unit/test_enemy.gd


func _init() -> void:
	var args := _parse_args()
	if args.is_empty():
		_print_usage()
		quit(1)
		return

	var node_type: String = args[0]
	var name_snake: String = args[1]

	var type_map := {
		"node2d": "Node2D",
		"characterbody2d": "CharacterBody2D",
		"area2d": "Area2D",
		"rigidbody2d": "RigidBody2D",
		"staticbody2d": "StaticBody2D",
		"control": "Control",
	}

	if node_type not in type_map:
		print("ERROR: Unknown type '%s'" % node_type)
		print("Valid types: %s" % ", ".join(type_map.keys()))
		quit(1)
		return

	var class_name_str: String = type_map[node_type]
	var pascal_name: String = _to_pascal(name_snake)

	print("=== Scaffold: %s (%s) ===" % [pascal_name, class_name_str])

	# Generate files
	_write_script(name_snake, class_name_str)
	_write_scene(name_snake, pascal_name, class_name_str)
	_write_test(name_snake, pascal_name, class_name_str)

	print("")
	print("=== Done! Created 3 files ===")
	quit()


func _parse_args() -> Array:
	var cmdline := OS.get_cmdline_user_args()
	if cmdline.size() < 2:
		return []
	return [cmdline[0].to_lower(), cmdline[1].to_lower()]


func _to_pascal(snake: String) -> String:
	var parts := snake.split("_")
	var result := ""
	for part in parts:
		if part.length() > 0:
			result += part[0].to_upper() + part.substr(1)
	return result


func _write_script(name_snake: String, class_name_str: String) -> void:
	var path := "res://scripts/%s.gd" % name_snake
	var content := "extends %s\n\n\n" % class_name_str
	content += "func _ready() -> void:\n\tpass\n\n\n"
	content += "func _process(delta: float) -> void:\n\tpass\n"

	var dir := DirAccess.open("res://")
	if not dir.dir_exists("scripts"):
		dir.make_dir("scripts")

	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(content)
	file.close()
	print("  Created: %s" % path)


func _write_scene(name_snake: String, pascal_name: String, class_name_str: String) -> void:
	var scene_dir := "res://scenes/%s" % name_snake
	var scene_path := "%s/%s.tscn" % [scene_dir, name_snake]
	var script_path := "res://scripts/%s.gd" % name_snake

	var dir := DirAccess.open("res://")
	if not dir.dir_exists("scenes/%s" % name_snake):
		dir.make_dir_recursive("scenes/%s" % name_snake)

	var content := "[gd_scene load_steps=2 format=3]\n\n"
	content += '[ext_resource type="Script" path="%s" id="1"]\n\n' % script_path
	content += '[node name="%s" type="%s"]\n' % [pascal_name, class_name_str]
	content += 'script = ExtResource("1")\n'

	var file := FileAccess.open(scene_path, FileAccess.WRITE)
	file.store_string(content)
	file.close()
	print("  Created: %s" % scene_path)


func _write_test(name_snake: String, pascal_name: String, class_name_str: String) -> void:
	var path := "res://tests/unit/test_%s.gd" % name_snake
	var scene_path := "res://scenes/%s/%s.tscn" % [name_snake, name_snake]

	var dir := DirAccess.open("res://")
	if not dir.dir_exists("tests/unit"):
		dir.make_dir_recursive("tests/unit")

	var content := "extends GutTest\n\n\n"
	content += "func test_%s_scene_loads() -> void:\n" % name_snake
	content += '\tvar scene := load("%s")\n' % scene_path
	content += '\tassert_not_null(scene, "%s scene should load")\n\n\n' % pascal_name
	content += "func test_%s_instantiates() -> void:\n" % name_snake
	content += '\tvar scene := load("%s")\n' % scene_path
	content += "\tvar node: %s = autofree(scene.instantiate())\n" % class_name_str
	content += '\tassert_not_null(node, "%s should instantiate")\n' % pascal_name
	content += '\tassert_not_null(node.get_script(), "%s should have script")\n' % pascal_name

	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(content)
	file.close()
	print("  Created: %s" % path)


func _print_usage() -> void:
	print("Usage: godot --headless -s res://tools/scaffold.gd -- <type> <name>")
	print("")
	print("Types: node2d, characterbody2d, area2d, rigidbody2d, staticbody2d, control")
	print("")
	print("Example:")
	print("  godot --headless -s res://tools/scaffold.gd -- characterbody2d enemy")
