extends Node2D

var started_attack: bool
var attacking: bool
var attack_start_time: int
var attack_end_time: int
var started_windup_time: int
@export var ATTACK_TIME_MS: int = 1000
@export var ATTACK_DELAY_MS: int = 1500
@export var WINDUP_TIME_MS: int = 400
@export var MAX_HEALTH: int = 1

var health: int

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$"enemy hitbox/attack hitbox".visible = false
	$"enemy hitbox/attack hitbox".monitoring = false
	attacking = false

func start_attack() -> void:
	print("attacking")
	attack_start_time = Time.get_ticks_msec()
	$"enemy hitbox/attack hitbox".visible = true
	$"enemy hitbox/attack hitbox".monitoring = true
	attacking = true

func end_attack() -> void:
	print("stopping attack")
	attack_end_time = Time.get_ticks_msec()
	$"enemy hitbox/attack hitbox".visible = false
	$"enemy hitbox/attack hitbox".monitoring = false
	attacking = false


# Called every physics frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta: float) -> void:
	var player_detected: bool = false
	
	var detected_bodies = $"enemy hitbox/player detector".get_overlapping_bodies()
	for body in detected_bodies:
		if body.name == "player":
			player_detected = true
	
	if (player_detected && !started_attack && !attacking && attack_end_time + ATTACK_DELAY_MS < Time.get_ticks_msec()):
		print("player detected - starting attack")
		started_attack = true
		started_windup_time = Time.get_ticks_msec()
	
	if (started_attack && !attacking && started_windup_time + WINDUP_TIME_MS < Time.get_ticks_msec()):
		started_attack = false
		start_attack()
	
	if (attacking && attack_start_time + ATTACK_TIME_MS < Time.get_ticks_msec()):
		end_attack()


func _on_attack_hitbox_body_entered(body: Node2D) -> void:
	if attacking and body.name == "player":
		body.take_damage()
		

func take_damage(damage: int = 1) -> void:
	health -= damage
	if health == 0:
		die()

func die() -> void:
	$".".queue_free()
