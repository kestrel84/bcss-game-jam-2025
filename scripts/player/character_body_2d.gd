extends CharacterBody2D

# exported variables
@export var MAX_SPEED: float = 500.0
@export var JUMP_VELOCITY: float = -600.0
@export var ACCEL: float = 0.1
@export var DECEL: float = 0.1

@export var MAX_HEALTH: int = 3
@export var INVULN_TIME_MS: int = 2000
@export var INITAL_SPAWN: Vector2 = Vector2(0,0)
@export var INVULN_OVERRIDE: bool = false

@export var HOOK_RANGE: int = 5000
@export var STIFFNESS: float = 10
@export var REST_LENGTH: float = 2
@export var DAMPING: float = 2


const DAMAGING_LAYERS = [4, 8]

# spawn point
var spawn_point: Vector2

# healthbar vars
var health: int # current player health
var last_damaged # last time player was damaged

@onready var healthbar = $healthbar

# grappling hook vars
var hook_active: bool = false
@onready var raycast: RayCast2D = $RayCast2D
@onready var line: Line2D = $Line2D
var tgt: Vector2 # location of target point in global coords

# system func; called once when the node 'enters the scene tree'
func _ready():
	spawn_point = INITAL_SPAWN
	health = MAX_HEALTH
	healthbar.add_heart(health)
	last_damaged = Time.get_ticks_msec()
	line.visible = false
	raycast.target_position = Vector2(HOOK_RANGE, 0)

# system func; called once each physics tick
func _physics_process(delta: float) -> void:
	# MOVEMENT
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	var direction := Input.get_axis("left", "right")
	if direction:
		velocity.x = lerp(velocity.x, MAX_SPEED * direction, ACCEL)
	else:
		velocity.x = lerp(velocity.x, 0.0, DECEL)
	
	# GRAPPLE
	# move the raycast target position to the direction of the mouse cursor times the hook length
	raycast.look_at(get_global_mouse_position())
	if Input.is_action_just_pressed("click"):
		hook_active = !hook_active
		line.visible = !line.visible
		if raycast.is_colliding() && hook_active:
			tgt = raycast.get_collision_point()
			print("set target at: ", tgt)
	
	if hook_active:
		swing(delta)
		update_line()
		
	
	
	# shmovement
	move_and_slide()
	
	# go through all collisions
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		# if you hit a damaging layer, take damage
		if DAMAGING_LAYERS.find(PhysicsServer2D.body_get_collision_layer(collision.get_collider_rid())) != -1:
			take_damage()
	

	
				
		
func update_line():
	line.set_point_position(1, to_local(tgt))
	
func swing(delta: float):
	# hook params TODO: extract to global inspector editable thingies

	# calcs
	var target_direction = global_position.direction_to(tgt)
	var target_distance = global_position.distance_to(tgt)
	
	var displacement = target_distance - REST_LENGTH
	
	var force: Vector2
	
	if displacement > 0:
		var spring_force_magnitude = STIFFNESS * displacement
		var spring_force = target_direction * spring_force_magnitude
		
		var velocity_dot = velocity.dot(target_direction)
		var damping = -DAMPING * velocity_dot * target_direction
		
		force = spring_force + damping
	
	velocity += force * delta
			
func take_damage(damage: int = 1):
	if INVULN_OVERRIDE: return
	var now = Time.get_ticks_msec()
	if now > last_damaged + INVULN_TIME_MS:
		print("ow")
		health -= damage
		last_damaged = now
		healthbar.remove_heart()
	if health == 0:
		die()
		
		
func die():
	$".".global_position = spawn_point
	health = MAX_HEALTH
	healthbar.add_heart(health)

func set_spawn(spawn: Vector2):
	spawn_point = spawn
	
