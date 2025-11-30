extends RigidBody2D

@export var GRAV: float = 1500 
@export var JUMP_VELOCITY: float = -600.0
@export var MAX_SPEED: float = 300.0
@export var ACCEL: float = 50
@export var DECEL: float = 100.0


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func _physics_process(delta: float):
	var velocity: Vector2 = Vector2()
	
	# gravity is handled by rigidbody by default
	
	print("linear velocity: ", linear_velocity)
	
	# jump
	if Input.is_action_just_pressed("jump") and linear_velocity.y <= 5:
		print("jumping")
		apply_impulse(Vector2(0,JUMP_VELOCITY))
		pass
	
	# side to side
#	var direction := Input.get_axis("left", "right")
#	if direction:
#		#apply_force(Vector2(direction * ACCEL, 0) * delta)
#		var force: Vector2 = Vector2(0, 0).lerp(Vector2(direction * MAX_SPEED, 0), (MAX_SPEED - abs(linear_velocity.x))/MAX_SPEED) * ACCEL
#		print("moving. force: ", force)
#		apply_force(force)
#		# now I need to increase it based on the difference between 0 and max_speed
#	elif abs(linear_velocity.x) > 0.5 :
#		# deceleration
#		var force: Vector2 = linear_velocity.lerp(Vector2(0,0), (MAX_SPEED - abs(linear_velocity.x))/MAX_SPEED) * DECEL
#		force = Vector2(-linear_velocity.x * DECEL, 0)
#		print("decelerating. force: ", force)
#		apply_force(force)

	var direction := Input.get_axis("left", "right")
	if direction:
		linear_velocity.x = lerp(linear)
	else:
		linear_velocity.x = move_toward(linear_velocity.x, 0, DECEL * delta)
		
	
	pass
	
