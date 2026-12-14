extends Node3D

@export var next_scene_path: String = "res://scenes/phase_2.tscn"

@onready var hud = $HUD

var total_coins: int = 0
var collected_coins: int = 0
var _level_completed: bool = false

func _ready() -> void:
	GameManager.current_level_path = scene_file_path
	_register_coins()
	_refresh_hud()

func _register_coins() -> void:
	total_coins = 0
	collected_coins = 0
	for child in _get_all_descendants(self):
		if child.has_signal("collected"):
			total_coins += 1
			if not child.collected.is_connected(_on_coin_collected):
				child.collected.connect(_on_coin_collected)

func _get_all_descendants(root_node: Node) -> Array[Node]:
	var result: Array[Node] = []
	for child in root_node.get_children():
		result.append(child)
		result.append_array(_get_all_descendants(child))
	return result

func _on_coin_collected() -> void:
	if _level_completed:
		return
	collected_coins += 1
	_refresh_hud()
	
	if total_coins > 0 and collected_coins >= total_coins:
		_level_completed = true
		call_deferred("_go_to_next_phase")

func _go_to_next_phase() -> void:
	get_tree().paused = false
	if next_scene_path != "" and ResourceLoader.exists(next_scene_path):
		get_tree().change_scene_to_file(next_scene_path)

func _refresh_hud() -> void:
	if hud != null and hud.has_method("update_coins"):
		hud.update_coins(collected_coins, total_coins)
