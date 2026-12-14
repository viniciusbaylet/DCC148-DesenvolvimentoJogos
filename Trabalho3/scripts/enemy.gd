extends CharacterBody3D

enum State { PATROL, CHASE, RETURN }

@export_group("Movement")
@export var patrol_speed: float = 4.0
@export var chase_speed: float = 6.5
@export var turn_speed: float = 8.0
@export var waypoint_reach_distance: float = 0.8

@export_group("Patrol & Chase")
@export var patrol_points: Array[Node3D] = []
@export var lose_target_distance: float = 16.0
@export var reload_on_hit: bool = true

@onready var nav_agent: NavigationAgent3D = $NavigationAgent3D
@onready var skin: Node3D = $BeeBotSkin
@onready var detection_area: Area3D = $DetectionArea

@export var end_screen: CanvasLayer

var state: State = State.PATROL
var player: Node3D = null
var _patrol_index: int = 0
var _home_position: Vector3 = Vector3.ZERO
var _gravity: float = -30.0
var _is_reloading: bool = false

func _ready() -> void:
	_home_position = global_position
	
	if detection_area != null:
		detection_area.body_entered.connect(_on_detection_body_entered)
		detection_area.body_exited.connect(_on_detection_body_exited)
	
	# Aguarda um frame para o NavigationServer sincronizar o mapa antes de pedir rota
	await get_tree().physics_frame
	_set_next_patrol_target()

func _physics_process(delta: float) -> void:
	if _is_reloading:
		return
	
	_update_state_transitions()
	
	var target_pos := _get_current_target_position()
	nav_agent.target_position = target_pos
	
	var speed := chase_speed if state == State.CHASE else patrol_speed
	var move_dir := Vector3.ZERO
	
	if not nav_agent.is_navigation_finished():
		var next_pos := nav_agent.get_next_path_position()
		var to_next := next_pos - global_position
		to_next.y = 0.0
		if to_next.length() > 0.05:
			move_dir = to_next.normalized()
	
	var y_vel := velocity.y
	velocity.x = move_dir.x * speed
	velocity.z = move_dir.z * speed
	velocity.y = y_vel + _gravity * delta
	
	move_and_slide()
	
	for i in range(get_slide_collision_count()):
		var col := get_slide_collision(i).get_collider()
	
	if _check_player_hit():
		_trigger_game_over()
		return
	
	if move_dir.length() > 0.05:
		_face_direction(move_dir, delta)
		if skin.has_method("move"):
			skin.move()
	else:
		if skin.has_method("idle"):
			skin.idle()

func _check_player_hit() -> bool:
	for i in range(get_slide_collision_count()):
		var collision := get_slide_collision(i)
		var collider := collision.get_collider()
		if collider != null and (collider.is_in_group("player") or collider.name == "Player"):
			return true
	return false

func _trigger_game_over() -> void:
	if _is_reloading:
		return
	_is_reloading = true
	
	if not reload_on_hit:
		return
	
	var tela_final := _find_end_screen()
	if tela_final != null and tela_final.has_method("mostrar_final"):
		tela_final.mostrar_final("Game Over", "O jogador bateu num inimigo!", "Tentar Novamente")
	else:
		get_tree().reload_current_scene()

func _find_end_screen() -> Node:
	if end_screen != null and is_instance_valid(end_screen):
		return end_screen
	var parent := get_parent()
	if parent != null:
		var direct := parent.get_node_or_null("End")
		if direct != null:
			return direct
	var root := get_tree().current_scene
	if root != null:
		return root.find_child("End", true, false)
	return null

func _update_state_transitions() -> void:
	match state:
		State.PATROL:
			if player != null:
				state = State.CHASE
			elif patrol_points.size() > 0 and global_position.distance_to(_get_current_patrol_point()) <= waypoint_reach_distance:
				_patrol_index = (_patrol_index + 1) % patrol_points.size()
		
		State.CHASE:
			if player == null:
				state = State.RETURN
			elif global_position.distance_to(player.global_position) > lose_target_distance:
				player = null
				state = State.RETURN
		
		State.RETURN:
			if player != null:
				state = State.CHASE
			elif global_position.distance_to(_home_position) <= waypoint_reach_distance:
				state = State.PATROL
				_set_next_patrol_target()

func _get_current_target_position() -> Vector3:
	match state:
		State.CHASE:
			if player != null:
				return player.global_position
			return _home_position
		State.RETURN:
			return _home_position
		_:
			return _get_current_patrol_point()

func _get_current_patrol_point() -> Vector3:
	if patrol_points.size() > 0:
		var pt := patrol_points[_patrol_index]
		if pt != null:
			return pt.global_position
	return _home_position

func _set_next_patrol_target() -> void:
	nav_agent.target_position = _get_current_patrol_point()

func _face_direction(dir: Vector3, delta: float) -> void:
	var target_angle := Vector3.FORWARD.signed_angle_to(dir, Vector3.UP)
	skin.rotation.y = lerp_angle(skin.rotation.y, target_angle, turn_speed * delta)

func _on_detection_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") or body.name == "Player":
		player = body
		state = State.CHASE

func _on_detection_body_exited(body: Node3D) -> void:
	if body == player:
		player = null
		if state == State.CHASE:
			state = State.RETURN
