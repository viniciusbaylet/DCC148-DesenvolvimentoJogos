extends CanvasLayer 

@onready var coins_label: Label = $CoinsLabel 

func update_coins(collected: int, total: int) -> void:
	coins_label.text = "Moedas: %d/%d" % [collected, total]
