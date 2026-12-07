extends Node

signal plankton_count_changed(plankton_count: int)
var score = 0

@onready var score_label: Label = %ScoreLabel


func add_point():
	score += 1
	score_label.text = " You have eaten " + str(score) + " plankton! "
	plankton_count_changed.emit(score)
