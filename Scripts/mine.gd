extends Area2D

@onready var killzone: Area2D = $Killzone
@export var offset = Vector2(300, 0)
@export var seconds_per_trip = 4.0
@export var bob_height = 12.0
@export var bob_speed = 2.0

var start_position = Vector2.ZERO
var swim_time = 0.0
var is_exploding = false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	add_to_group("mines")
	start_position = global_position
	body_entered.connect(_on_body_entered)
	sprite.play("idle")

func _physics_process(delta: float) -> void:
	if is_exploding:
		return
	swim_time += delta
	var progress = 0.5 - 0.5 * cos(swim_time * PI / seconds_per_trip)
	var side_direction = offset.orthogonal().normalized()
	var bob = side_direction * sin(swim_time * bob_speed) * bob_height
	global_position = start_position + offset * progress + bob

func _on_body_entered(body: Node) -> void:
	if is_exploding or not body.is_in_group("boss"):
		return
	is_exploding = true
	killzone.set_deferred("monitoring", false)
	set_deferred("monitoring", false)
	body.take_hit()
	sprite.play("explode")
	await sprite.animation_finished
	queue_free()
