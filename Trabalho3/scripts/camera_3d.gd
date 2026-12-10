extends Camera3D

@export var lerp_power: float = 1.0
@onready var spring_position: Node3D = $"../SpringArm3D/SpringPosition"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	position = lerp(position, spring_position.position, delta * lerp_power)
