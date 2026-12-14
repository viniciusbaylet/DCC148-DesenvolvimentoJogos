extends Area3D

signal collected

@export var rot_speed: float = 60.0
var is_collected: bool = false

@onready var mesh: MeshInstance3D = get_node_or_null("MeshInstance3D")
@onready var coin_sound: AudioStreamPlayer = get_node_or_null("CoinSound")

func _ready() -> void:
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	rotate_y(deg_to_rad(rot_speed) * delta)

func _on_body_entered(body: Node3D) -> void:
	if is_collected:
		return
	if body.name == "Player" or body.is_in_group("player"):
		is_collected = true
		collected.emit()
		if coin_sound != null and coin_sound.stream != null:
			if mesh != null:
				mesh.visible = false
			set_deferred("monitoring", false)
			set_deferred("monitorable", false)
			coin_sound.play()
			await coin_sound.finished
		queue_free()
