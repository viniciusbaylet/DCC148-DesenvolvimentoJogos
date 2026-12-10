extends CharacterBody3D

@export_group("Movement")
@export var move_speed: float = 8.0
@export var acceleration: float = 20.0
@export var rotation_speed: float = 12.0
@export var jump_impulse: float = 12.0

@onready var camera_3d: Camera3D = $SpringArmPivot/Camera3D
@onready var gobot_skin: GobotSkin = $GobotSkin

var last_movement_direction = Vector3.BACK
var gravity = -30.0

func _physics_process(delta: float) -> void:
	var raw_input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var forward := camera_3d.global_basis.z 
	var right := camera_3d.global_basis.x
	
	var move_direction := forward * raw_input.y + right * raw_input.x 
	move_direction.y = 0.0
	move_direction = move_direction.normalized()
	
	var y_velocity = velocity.y
	velocity.y = 0.0
	velocity = velocity.move_toward(move_direction * move_speed, acceleration * delta)
	velocity.y = y_velocity + gravity * delta
	
	var is_starting_jump = Input.is_action_just_pressed("jump") and is_on_floor()
	if is_starting_jump:
		velocity.y = jump_impulse
		
	move_and_slide()
	
	if move_direction.length() > 0.2:
		last_movement_direction = move_direction
	var target_angle = Vector3.BACK.signed_angle_to(last_movement_direction,Vector3.UP)
	gobot_skin.global_rotation.y = lerp_angle(gobot_skin.rotation.y, target_angle, rotation_speed * delta)
	
	if is_starting_jump:
		gobot_skin.jump()
	elif not is_on_floor() and velocity.y < 0:
		gobot_skin.fall()
	elif is_on_floor():
		var ground_speed = velocity.length()
		if ground_speed > 0.0:
			gobot_skin.move()
		else:
			gobot_skin.idle()
