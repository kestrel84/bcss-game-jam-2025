extends GridContainer

var hearts = []


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func add_heart(num: int = 1):
	for i in range(num):
		hearts.push_front(load('res://subscenes/heart.tscn').instantiate())
		add_child(hearts[0])

func remove_heart(num: int = 1):
	for i in range(num):
		var instance = hearts.pop_back()
		if instance != null:
			remove_child(instance)
