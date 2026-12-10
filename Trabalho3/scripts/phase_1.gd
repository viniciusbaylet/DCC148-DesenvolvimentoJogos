extends Node3D

@onready var hud = $HUD 

var total_coins: int = 0
var collected_coins: int = 0

func _ready() -> void:
	for child in get_children():
		if child.has_signal("collected"):
			total_coins += 1
			child.collected.connect(_on_coin_collected)
	
	_refresh_hud()

func _on_coin_collected() -> void:
	collected_coins += 1
	_refresh_hud()

func _refresh_hud() -> void:
	if hud != null and hud.has_method("update_coins"):
		hud.update_coins(collected_coins, total_coins)
