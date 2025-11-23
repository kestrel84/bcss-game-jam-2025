extends CharacterBody2D

# exported variables
@export var SPEED: float = 300.0
@export var JUMP_VELOCITY: float = -600.0
@export var ACCEL: float = 50
@export var GRAV: float = 1500

@export var MAX_HEALTH: int = 3
@export var INVULN_TIME_MS: int = 2000
@export var INITAL_SPAWN: Vector2 = Vector2(0,0)

@export var HOOK_RANGE: int = 5000
@export var HOOK_SPEED: int = 1000


const DAMAGING_LAYERS = [4, 8]

# spawn point
var spawn_point: Vector2

# healthbar vars
var health: int # current player health
var last_damaged # last time player was damaged

@onready var healthbar = $healthbar

# grappling hook vars
var hook_active: bool = false
var hook_point: StaticBody2D
var hook_coords: Vector2
var hook_joint: DampedSpringJoint2D
var hook_line: Line2D
var hook_swinger: RigidBody2D

# system func; called once when the node 'enters the scene tree'
func _ready():
	spawn_point = INITAL_SPAWN
	health = MAX_HEALTH
	healthbar.add_heart(health)
	last_damaged = Time.get_ticks_msec()
	
	hook_point = $"grappling hook/hookpoint"
	hook_joint = $"grappling hook/hookjoint"
	hook_line = $"grappling hook/hookline"
	hook_swinger = $"grappling hook/hookswinger"

# system func; called once each physics tick
func _physics_process(delta: float) -> void:
	# MOVEMENT
	# Add the gravity.
	if not is_on_floor():
		velocity += Vector2(0, GRAV) * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	var direction := Input.get_axis("left", "right")
	if direction:
		velocity.x = move_toward(velocity.x, direction * SPEED, ACCEL)
		#velocity.x += direction * SPEED * delta
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	
	# hook velocity 
	if hook_active:
		pass
		#velocity += hook_swinger.linear_velocity
	#else:
		#hook_swinger.position = Vector2(0,0)
	
	# shmovement
	move_and_slide()
	
	# go through all collisions
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		
		# if you hit a damaging layer, take damage
		if DAMAGING_LAYERS.find(PhysicsServer2D.body_get_collision_layer(collision.get_collider_rid())) != -1:
			take_damage()
	
	# GRAPPLE
	# move the raycast target position to the direction of the mouse cursor times the hook length
	var raycast = $"grappling hook/hookcast"
	raycast.target_position = (get_global_mouse_position() - raycast.global_position).normalized() * HOOK_RANGE
	
	# see what it hits
	if raycast.is_colliding():
		if PhysicsServer2D.body_get_collision_layer(raycast.get_collider_rid()) == 2 && Input.is_action_just_pressed("click"):
			if (!hook_active): 
				hook_coords = raycast.get_collision_point()
				print("grappling to point ", hook_coords)
				hook_point.global_position = hook_coords
				hook_line.clear_points()
				hook_line.points = [Vector2(0,0), hook_coords - global_position]
				hook_line.visible = true
				hook_swinger.freeze = false
				hook_active = true
			else:
				print("disabling grapple")
				hook_active = false
				hook_line.clear_points()
				hook_line.visible = false
				#hook_swinger.to_local(Vector2(0,0)) 
				hook_swinger.freeze = true
				
		
		# print("raycast hit layer ", PhysicsServer2D.body_get_collision_layer(raycast.get_collider_rid()), " at point ", raycast.get_collision_point())
	
	
	# update the position of the hook point and line
	hook_point.global_position = hook_coords
	hook_line.points = [Vector2(0,0), hook_coords - global_position]
			
func take_damage(damage: int = 1):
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
	
