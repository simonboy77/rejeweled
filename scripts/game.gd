extends Node

# TODO: test how ternary operators work. are the return values checked before the true/false check?
# would the following cause an invalid read when worldIndex is >= get_world_count() ?
# worlds[worldIndex].size() if (worldIndex < get_world_count()) else 0
# return 0 if (worldIndex >= get_world_count()) else worlds[worldIndex].size()

func _ready() -> void:
	randomize()

func _process(_delta) -> void:
	pass

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_WM_GO_BACK_REQUEST:
			%Navigator.back()
