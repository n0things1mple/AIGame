extends Node2D

var score := 0
var total_coins := 8

@onready var score_label: Label = $UI/ScoreLabel
@onready var message_label: Label = $UI/MessageLabel
@onready var player: CharacterBody2D = $Player


func _ready() -> void:
	message_label.visible = false
	_spawn_coins()
	_update_score_display()


func _spawn_coins() -> void:
	var viewport_size := get_viewport_rect().size
	var coin_scene := preload("res://scenes/coin.tscn")

	for i in total_coins:
		var coin: Area2D = coin_scene.instantiate()
		# Random position with margin
		coin.position = Vector2(
			randf_range(60, viewport_size.x - 60), randf_range(80, viewport_size.y - 60)
		)
		coin.collected.connect(_on_coin_collected)
		add_child(coin)


func _on_coin_collected() -> void:
	score += 1
	_update_score_display()

	if score >= total_coins:
		message_label.text = "You Win! Press R to restart"
		message_label.visible = true


func _update_score_display() -> void:
	score_label.text = "Score: %d / %d" % [score, total_coins]


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_tree().quit()
	if event is InputEventKey and event.pressed and event.keycode == KEY_R:
		get_tree().reload_current_scene()
