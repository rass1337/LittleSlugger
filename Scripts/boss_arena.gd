extends Node2D

@export var boss: Node2D
@export var intro_cutscene: CanvasLayer
@export var first_hit_cutscene: CanvasLayer
@export var defeat_cutscene: CanvasLayer

func _ready() -> void:
	boss.is_active = false
	boss.hit_taken.connect(_on_boss_hit_taken)
	boss.defeated.connect(_on_boss_defeated)
	_play_cutscene_then(intro_cutscene, _wake_boss)

func _on_boss_hit_taken(hit_number: int) -> void:
	if hit_number != 1:
		return
	boss.is_active = false
	_clear_projectiles()
	_play_cutscene_then(first_hit_cutscene, _wake_boss)

func _on_boss_defeated() -> void:
	_clear_projectiles()
	_play_cutscene_then(defeat_cutscene, PlayerProgress.respawn_player)

func _wake_boss() -> void:
	boss.is_active = true

func _clear_projectiles() -> void:
	get_tree().call_group("projectiles", "queue_free")

func _play_cutscene_then(cutscene: CanvasLayer, on_finished: Callable) -> void:
	cutscene.finished.connect(on_finished, CONNECT_ONE_SHOT)
	cutscene.play()
