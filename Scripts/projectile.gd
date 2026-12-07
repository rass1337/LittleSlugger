class_name Projectile
extends Node2D

@export var speed = 300.0
@export var lifetime = 6.0
var direction = Vector2.RIGHT
var is_impacting = false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var wall_detector: Area2D = $WallDetector
@onready var killzone: Area2D = $Killzone

func _ready() -> void:
	add_to_group("projectiles")
	wall_detector.body_entered.connect(_on_wall_detector_body_entered)
	wall_detector.area_entered.connect(_on_wall_detector_area_entered)
	sprite.play("fly")

func _physics_process(delta: float) -> void:
	if is_impacting:
		return
	global_position += direction * speed * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()

func _on_wall_detector_body_entered(body: Node) -> void:
	if is_impacting or body.is_in_group("boss"):
		return
	_impact(body.is_in_group("player"))
	
func _on_wall_detector_area_entered(area: Area2D) -> void:
	if is_impacting or not area.is_in_group("mines"):
		return
	_impact(false)

func _impact(hit_player: bool) -> void:
	is_impacting = true
	wall_detector.set_deferred("monitoring", false)
	if not hit_player:
		killzone.set_deferred("monitoring", false)
	sprite.play("impact")
	await sprite.animation_finished
	queue_free()

static func fire_ring(scene: PackedScene, parent: Node, origin: Vector2, count: int, angle_offset: float) -> void:
	for i in count:
		var projectile: Projectile = scene.instantiate()
		parent.add_child(projectile)
		projectile.global_position = origin
		projectile.direction = Vector2.from_angle(angle_offset + TAU * i / count)
		projectile.rotation = projectile.direction.angle()
