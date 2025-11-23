extends Node2D

var hit;

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hit = false

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.name == "player" && !hit:
		hit = true
		$Label.text = "FLAG (HIT)"
		body.set_spawn($".".global_position) # Replace with function body.
		
