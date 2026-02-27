extends Area2D

signal collected

var rotation_speed := 3.0


func _process(delta: float) -> void:
	rotation += rotation_speed * delta


func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		collected.emit()
		queue_free()
