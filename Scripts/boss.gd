extends CharacterBody2D
## Floats after the player while the player is inside its DetectRadius. Shoots rings of projectiles
## whenever it is active, no matter where the player is. Gets nastier with every mine hit
## and dies on the last one.

signal hit_taken(hit_number: int)
signal defeated

@export var projectile_scene: PackedScene
@export var speed: float = 130.0
@export var acceleration: float = 150.0
@export var bob_height: float = 8.0
@export var bob_speed: float = 1.0
@export var hits_to_defeat: int = 4
@export var hit_immunity_seconds: float = 1.0
@export var base_fire_interval: float = 2.5
@export var fire_interval_step: float = 0.5
@export var min_fire_interval: float = 0.5
@export var base_projectile_count: int = 3
@export var extra_projectiles_per_hit: int = 2

var player = null
var is_active = true
var is_immune = false
var hits_taken = 0
var fire_timer = 0.0
var ring_angle_offset = 0.0
var bob_time = 0.0
var sprite_rest_position = Vector2.ZERO

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var killzone: Area2D = $Killzone
@onready var detect_radius: Area2D = $DetectRadius

func _ready() -> void:
	add_to_group("boss")
	detect_radius.body_entered.connect(_on_detect_radius_body_entered)
	detect_radius.body_exited.connect(_on_detect_radius_body_exited)
	fire_timer = base_fire_interval
	sprite_rest_position = sprite.position
	sprite.play("idle")

# Bobbing is visual only and runs even during cutscenes. Only the sprite moves, not the hitbox.
func _process(delta: float) -> void:
	bob_time += delta
	sprite.position = sprite_rest_position + Vector2(0, sin(bob_time * bob_speed) * bob_height)

func _physics_process(delta: float) -> void:
	if not is_active:
		return
	if player:
		_chase_player(delta)
	else:
		_drift_to_a_stop(delta)
	_count_down_to_next_shot(delta)

func _chase_player(delta: float) -> void:
	var direction = global_position.direction_to(player.global_position)
	velocity = velocity.move_toward(direction * speed, acceleration * delta)
	move_and_slide()

# No player in range: no going home, the boss glides to a halt where it is.
func _drift_to_a_stop(delta: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, acceleration * delta)
	move_and_slide()

func _count_down_to_next_shot(delta: float) -> void:
	fire_timer -= delta
	if fire_timer <= 0.0:
		_fire_ring()
		fire_timer = _current_fire_interval()

func _current_fire_interval() -> float:
	return max(min_fire_interval, base_fire_interval - fire_interval_step * hits_taken)

func _fire_ring() -> void:
	var count = base_projectile_count + extra_projectiles_per_hit * hits_taken
	ring_angle_offset += 0.3
	Projectile.fire_ring(projectile_scene, get_parent(), global_position, count, ring_angle_offset)

func _on_detect_radius_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		player = body

func _on_detect_radius_body_exited(body: Node) -> void:
	if body.is_in_group("player"):
		player = null

# Called by the mines.
func take_hit() -> void:
	if is_immune or not is_active:
		return
	hits_taken += 1
	if hits_taken >= hits_to_defeat:
		_defeat()
		return
	hit_taken.emit(hits_taken)
	_flash_and_be_immune()

func _flash_and_be_immune() -> void:
	is_immune = true
	var tween = create_tween()
	tween.tween_property(sprite, "modulate", Color(1.0, 0.3, 0.3), 0.1)
	tween.tween_property(sprite, "modulate", Color.WHITE, hit_immunity_seconds - 0.1)
	await tween.finished
	is_immune = false

func _defeat() -> void:
	is_active = false
	velocity = Vector2.ZERO
	killzone.set_deferred("monitoring", false)
	defeated.emit()
	var tween = create_tween()
	tween.tween_property(sprite, "modulate:a", 0.0, 1.0)
	await tween.finished
	queue_free()
