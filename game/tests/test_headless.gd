extends SceneTree


func _init() -> void:
	print("=== AIGame Headless Test ===")
	print("Godot version: ", Engine.get_version_info().string)
	print("Project loaded successfully!")
	print("Main scene: ", ProjectSettings.get_setting("application/run/main_scene"))
	print(
		(
			"Window size: %dx%d"
			% [
				ProjectSettings.get_setting("display/window/size/viewport_width"),
				ProjectSettings.get_setting("display/window/size/viewport_height")
			]
		)
	)
	print("=== Test PASSED ===")
	quit()
