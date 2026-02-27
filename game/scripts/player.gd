extends CharacterBody2D

const SPEED := 300.0

@onready var sprite: Sprite2D = $Sprite
@onready var collision: CollisionShape2D = $Collision


func _ready() -> void:
	pass


func _physics_process(_delta: float) -> void:
	var direction := Vector2.ZERO
	direction.x = Input.get_axis("ui_left", "ui_right")
	direction.y = Input.get_axis("ui_up", "ui_down")

	if direction.length() > 0:
		direction = direction.normalized()

	velocity = direction * SPEED
	move_and_slide()

	# Keep player within screen bounds
	var viewport_size := get_viewport_rect().size
	position = position.clamp(Vector2(16, 16), viewport_size - Vector2(16, 16))
