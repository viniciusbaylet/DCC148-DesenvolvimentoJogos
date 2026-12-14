extends Node3D

@export var end_scene_path: String = "res://scenes/end.tscn"
@export var victory_title: String = "Vitória!"
@export var victory_message: String = "Você coletou todas as moedas e concluiu o jogo!"
@export var restart_button_text: String = "Menu Inicial"

@onready var hud = get_node_or_null("HUD")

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
		call_deferred("_show_victory_screen")

func _show_victory_screen() -> void:
	var end_node := _find_or_create_end_screen()
	if end_node != null and end_node.has_method("mostrar_final"):
		end_node.mostrar_final(victory_title, victory_message, restart_button_text, true)

func _find_or_create_end_screen() -> Node:
	for child in find_children("*", "", true, false):
		if child.has_method("mostrar_final"):
			return child
	
	if end_scene_path != "" and ResourceLoader.exists(end_scene_path):
		var packed := load(end_scene_path) as PackedScene
		if packed != null:
			var instance := packed.instantiate()
			add_child(instance)
			return instance
	return null

func _refresh_hud() -> void:
	if hud != null and hud.has_method("update_coins"):
		hud.update_coins(collected_coins, total_coins)
