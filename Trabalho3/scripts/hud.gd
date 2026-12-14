extends CanvasLayer 

@onready var coins_label: Label = $CoinsLabel 

func update_coins(collected: int, total: int) -> void:
	if coins_label != null:
		coins_label.text = "Moedas: %d/%d" % [collected, total]
