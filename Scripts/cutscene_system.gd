extends CanvasLayer
## Shows full-screen images one after another. Space or left click advances.

signal finished

@export var cutscene_id = ""
@export var play_only_once = false
@export var play_on_ready = false
@export var slide_textures: Array[Texture2D]

@onready var slide_display: TextureRect = $SlideDisplay

var slide_index = -1
var is_playing = false
var player: Node

func _ready() -> void:
	hide()
	if play_on_ready:
		play()

func play() -> void:
	if is_playing or slide_textures.is_empty():
		return
	if play_only_once and PlayerProgress.played_cutscene_ids.has(cutscene_id):
		finished.emit()
		return
	PlayerProgress.played_cutscene_ids[cutscene_id] = true
	player = get_tree().get_first_node_in_group("player")
	if player:
		player.controllable = false
	is_playing = true
	slide_index = -1
	show()
	_show_next_slide()

func _input(event: InputEvent) -> void:
	if not is_playing:
		return
	var is_advance_pressed = event.is_action_pressed("ui_accept") \
		or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT)
	if is_advance_pressed:
		get_viewport().set_input_as_handled()
		_show_next_slide()

func _show_next_slide() -> void:
	slide_index += 1
	if slide_index >= slide_textures.size():
		_end()
		return
	slide_display.texture = slide_textures[slide_index]

func _end() -> void:
	is_playing = false
	hide()
	if player:
		player.controllable = true
	finished.emit()
