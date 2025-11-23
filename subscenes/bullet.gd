extends Node2D

@export var direction: Vector2 = Vector2(-1,0)
@export var speed: int = 100
	
func _physics_process(delta: float):
	transform = transform.translated(direction * speed * delta)

func _on_rigid_body_2d_body_entered(body: Node2D) -> void:
	if body.name == "player":
		body.take_damage()
	if body.name == "level":
		destroy()

func destroy():
	$".".queue_free()
