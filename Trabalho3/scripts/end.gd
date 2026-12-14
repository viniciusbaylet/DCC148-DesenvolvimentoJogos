extends CanvasLayer

@export var menu_scene_path: String = "res://scenes/credits.tscn"

@onready var reason_title: Label = $VBoxContainer/Label
@onready var reason_label: Label = $VBoxContainer/Label2
@onready var restart_button: Button = $VBoxContainer/BackButton
@onready var game_over_sound: AudioStreamPlayer = get_node_or_null("GameOverSound")
@onready var victory_sound: AudioStreamPlayer = get_node_or_null("VictorySound")

var _return_to_menu_on_click: bool = false

func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	if restart_button != null:
		restart_button.process_mode = Node.PROCESS_MODE_ALWAYS
		if not restart_button.pressed.is_connected(_on_back_button_pressed):
			restart_button.pressed.connect(_on_back_button_pressed)

func mostrar_final(titulo: String, motivo: String, texto_botao: String, voltar_ao_menu: bool = false) -> void:
	_return_to_menu_on_click = voltar_ao_menu
	reason_title.text = titulo
	reason_label.text = motivo
	restart_button.text = texto_botao
	visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true
	_stop_level_music()
	if voltar_ao_menu:
		if victory_sound != null and victory_sound.stream != null:
			victory_sound.play()
	else:
		if game_over_sound != null and game_over_sound.stream != null:
			game_over_sound.play()

func _stop_level_music() -> void:
	var parent := get_parent()
	if parent != null:
		var music := parent.get_node_or_null("MusicPlayer") as AudioStreamPlayer
		if music != null and music.playing:
			music.stop()

func _on_back_button_pressed() -> void:
	get_tree().paused = false
	if _return_to_menu_on_click:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		if menu_scene_path != "" and ResourceLoader.exists(menu_scene_path):
			get_tree().change_scene_to_file(menu_scene_path)
			return

	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var target_path: String = ""
	if Engine.has_singleton("GameManager") or get_node_or_null("/root/GameManager") != null:
		target_path = str(GameManager.current_level_path)
	if target_path != "" and ResourceLoader.exists(target_path):
		get_tree().change_scene_to_file(target_path)
	else:
		get_tree().reload_current_scene()
