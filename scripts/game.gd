extends Node2D

func _ready() -> void:
	randomize();

func _process(_delta) -> void:
	pass

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_WM_GO_BACK_REQUEST:
			$Screens.back()
