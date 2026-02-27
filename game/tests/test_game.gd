extends SceneTree


func _init() -> void:
	print("=== AIGame Demo Test ===")

	# Test 1: Project settings
	var main_scene: String = ProjectSettings.get_setting("application/run/main_scene")
	assert(main_scene == "res://scenes/game.tscn", "Main scene should be game.tscn")
	print("[PASS] Main scene is correctly set: %s" % main_scene)

	# Test 2: Load scenes
	var game_scene := load("res://scenes/game.tscn")
	assert(game_scene != null, "Game scene should load")
	print("[PASS] Game scene loaded")

	var player_scene := load("res://scenes/player.tscn")
	assert(player_scene != null, "Player scene should load")
	print("[PASS] Player scene loaded")

	var coin_scene := load("res://scenes/coin.tscn")
	assert(coin_scene != null, "Coin scene should load")
	print("[PASS] Coin scene loaded")

	# Test 3: Instantiate and check player
	var player: CharacterBody2D = player_scene.instantiate()
	assert(player != null, "Player should instantiate")
	assert(player.has_node("Sprite"), "Player should have Sprite child")
	assert(player.has_node("Collision"), "Player should have Collision child")
	print("[PASS] Player scene structure valid (Sprite + Collision)")

	# Test 4: Instantiate and check coin
	var coin: Area2D = coin_scene.instantiate()
	assert(coin != null, "Coin should instantiate")
	assert(coin.has_node("Sprite"), "Coin should have Sprite child")
	assert(coin.has_node("Collision"), "Coin should have Collision child")
	assert(coin.has_signal("collected"), "Coin should have collected signal")
	print("[PASS] Coin scene structure valid (Sprite + Collision + signal)")

	# Test 5: Instantiate game and check structure
	var game: Node2D = game_scene.instantiate()
	assert(game != null, "Game should instantiate")
	assert(game.has_node("Player"), "Game should have Player node")
	assert(game.has_node("UI"), "Game should have UI node")
	assert(game.has_node("UI/ScoreLabel"), "Game should have ScoreLabel")
	assert(game.has_node("UI/MessageLabel"), "Game should have MessageLabel")
	assert(game.has_node("Background"), "Game should have Background")
	print("[PASS] Game scene structure valid")

	# Test 6: Check scripts loaded
	assert(game.get_script() != null, "Game should have script attached")
	assert(player.get_script() != null, "Player should have script attached")
	assert(coin.get_script() != null, "Coin should have script attached")
	print("[PASS] All scripts attached correctly")

	print("")
	print("=== All 6 tests PASSED ===")
	print("Demo is ready to play!")
	quit()
