extends Node2D

@export var SHOT_INTERVAL_MS: int = 3000 
@export var DIRECTION: Vector2 = Vector2(-1, 0)
@export var MAX_HEALTH: int = 1

var health: int

var last_shot: float

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	health = MAX_HEALTH
	if DIRECTION.x < 0:
		$"turret hitbox/AnimatedSprite2D".flip_h = true
	last_shot = Time.get_ticks_msec()

func shoot() -> void:
	var bullet = load('res://subscenes/bullet.tscn').instantiate()
	bullet.direction = DIRECTION
	bullet.global_position = global_position
	$"/root".add_child(bullet)
	last_shot = Time.get_ticks_msec()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if last_shot + SHOT_INTERVAL_MS < Time.get_ticks_msec():
		shoot()

func take_damage(damage: int = 1) -> void:
	health -= damage
	if health == 0:
		die()

func die() -> void:
	$".".queue_free()
