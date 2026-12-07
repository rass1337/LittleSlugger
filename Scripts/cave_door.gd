extends Node2D
## Boss door: closed until enough plankton is collected, then opens and leads to the boss level.

@export var plankton_needed = 10
@export var boss_level_scene: PackedScene
@export var plankton_tracker: Node

@onready var door_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var detect_player: Area2D = $DetectPlayer
@onready var block_shape: CollisionShape2D = $Block/CollisionShape2D
@onready var enter_zone: Area2D = $EnterZone
@onready var respawn_point: Marker2D = $RespawnPoint
@onready var locked_message: CanvasLayer = $LockedMessage
@onready var enough_plankton_message: CanvasLayer = $EnoughPlanktonMessage

var collected_plankton_count = 0
var is_open = false

func _ready() -> void:
	detect_player.body_entered.connect(_on_detect_player_body_entered)
	enter_zone.body_entered.connect(_on_enter_zone_body_entered)
	plankton_tracker.plankton_count_changed.connect(_on_plankton_count_changed)
	if PlayerProgress.door_open:
		_set_door_already_open()
	else:
		door_sprite.animation = "closedOpen"
		door_sprite.frame = 0
		door_sprite.pause()

func _on_plankton_count_changed(plankton_count: int) -> void:
	collected_plankton_count = plankton_count
	if plankton_count >= plankton_needed:
		enough_plankton_message.play()

func _on_detect_player_body_entered(body: Node) -> void:
	if is_open or not body.is_in_group("player"):
		return
	if collected_plankton_count >= plankton_needed:
		_open_door()
	else:
		locked_message.play()

func _open_door() -> void:
	is_open = true
	PlayerProgress.door_open = true
	PlayerProgress.set_respawn_point(get_tree().current_scene.scene_file_path, respawn_point.global_position)
	door_sprite.play("closedOpen")
	await door_sprite.animation_finished
	block_shape.set_deferred("disabled", true)
	enter_zone.set_deferred("monitoring", true)

func _set_door_already_open() -> void:
	is_open = true
	door_sprite.animation = "closedOpen"
	door_sprite.frame = door_sprite.sprite_frames.get_frame_count("closedOpen") - 1
	door_sprite.pause()
	block_shape.disabled = true
	enter_zone.monitoring = true

func _on_enter_zone_body_entered(body: Node) -> void:
	if not is_open or not body.is_in_group("player"):
		return
	if boss_level_scene == null:
		push_warning("Door has no boss_level_scene assigned.")
		return
	Engine.time_scale = 1.0
	get_tree().change_scene_to_packed.call_deferred(boss_level_scene)
