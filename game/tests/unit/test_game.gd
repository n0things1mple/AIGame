extends GutTest
## GUT unit tests for core game functionality.


func test_main_scene_is_game() -> void:
	var main_scene: String = ProjectSettings.get_setting("application/run/main_scene")
	assert_eq(main_scene, "res://scenes/game.tscn", "Main scene should be game.tscn")


func test_game_scene_loads() -> void:
	var scene := load("res://scenes/game.tscn")
	assert_not_null(scene, "Game scene should load")


func test_player_scene_loads() -> void:
	var scene := load("res://scenes/player.tscn")
	assert_not_null(scene, "Player scene should load")


func test_coin_scene_loads() -> void:
	var scene := load("res://scenes/coin.tscn")
	assert_not_null(scene, "Coin scene should load")


func test_player_structure() -> void:
	var scene := load("res://scenes/player.tscn")
	var player: CharacterBody2D = autofree(scene.instantiate())
	assert_not_null(player, "Player should instantiate")
	assert_true(player.has_node("Sprite"), "Player should have Sprite child")
	assert_true(player.has_node("Collision"), "Player should have Collision child")
	assert_not_null(player.get_script(), "Player should have script attached")


func test_coin_structure() -> void:
	var scene := load("res://scenes/coin.tscn")
	var coin: Area2D = autofree(scene.instantiate())
	assert_not_null(coin, "Coin should instantiate")
	assert_true(coin.has_node("Sprite"), "Coin should have Sprite child")
	assert_true(coin.has_node("Collision"), "Coin should have Collision child")
	assert_true(coin.has_signal("collected"), "Coin should have collected signal")
	assert_not_null(coin.get_script(), "Coin should have script attached")


func test_game_structure() -> void:
	var scene := load("res://scenes/game.tscn")
	var game: Node2D = autofree(scene.instantiate())
	assert_not_null(game, "Game should instantiate")
	assert_true(game.has_node("Player"), "Game should have Player node")
	assert_true(game.has_node("UI"), "Game should have UI node")
	assert_true(game.has_node("UI/ScoreLabel"), "Game should have ScoreLabel")
	assert_true(game.has_node("UI/MessageLabel"), "Game should have MessageLabel")
	assert_true(game.has_node("Background"), "Game should have Background")
	assert_not_null(game.get_script(), "Game should have script attached")
