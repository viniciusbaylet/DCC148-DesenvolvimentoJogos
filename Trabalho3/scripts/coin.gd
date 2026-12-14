extends Area3D

signal collected

@export var rot_speed: float = 60.0
var is_collected: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	rotate_y(deg_to_rad(rot_speed) * delta)

func _on_body_entered(body: Node3D) -> void:
	if is_collected:
		return
	if body.name == "Player" or body.is_in_group("player"):
		is_collected = true
		collected.emit()
		queue_free()
