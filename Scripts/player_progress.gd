extends Node


var played_cutscene_ids = {}
var door_open = false
var respawn_location = ""
var respawn_position = Vector2.ZERO

func set_respawn_point(scene_path: String, spawn_position: Vector2) -> void:
	respawn_location = scene_path
	respawn_position = spawn_position

func has_respawn_point_in(scene_path: String) -> bool:
	return respawn_location == scene_path

func respawn_player() -> void:
	Engine.time_scale = 1.0
	var current_scene_path = get_tree().current_scene.scene_file_path
	if respawn_location != "" and respawn_location != current_scene_path:
		get_tree().change_scene_to_file(respawn_location)
	else:
		get_tree().reload_current_scene()
