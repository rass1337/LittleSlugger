extends Node2D
## Puts the player at the saved respawn point when the level starts.

func _ready() -> void:
	var player = get_tree().get_first_node_in_group("player")
	if player and PlayerProgress.has_respawn_point_in(scene_file_path):
		player.global_position = PlayerProgress.respawn_position
