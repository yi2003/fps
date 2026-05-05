extends CharacterBody3D

@export var health: int = 3
@export var move_speed: float = 2.0
@export var bob_height: float = 0.3
@export var bob_speed: float = 2.0

var player: Node3D
var start_y: float
var bob_time: float
var is_dead: bool = false

@onready var hurt_sound: AudioStreamPlayer3D = $HurtSound
@onready var death_sound: AudioStreamPlayer3D = $DeathSound


func _ready() -> void:
	add_to_group("mob")
	start_y = global_position.y
	bob_time = randf() * TAU
	_update_player_ref()


func _update_player_ref() -> void:
	var players := get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		player = players[0]


func _physics_process(delta: float) -> void:
	if player == null:
		_update_player_ref()

	bob_time += delta * bob_speed
	var target_y := start_y + sin(bob_time) * bob_height
	global_position.y = target_y

	if player != null:
		var dir := (player.global_position - global_position).normalized()
		dir.y = 0
		if dir.length() > 0.1:
			global_position.x += dir.x * move_speed * delta
			global_position.z += dir.z * move_speed * delta
			look_at(global_position - dir, Vector3.UP)


func take_damage(amount: int) -> void:
	if is_dead:
		return
	health -= amount
	if health <= 0:
		die()
	else:
		hurt_sound.play()


func die() -> void:
	is_dead = true
	collision_layer = 0
	$Model.visible = false
	remove_child(death_sound)
	get_tree().root.add_child(death_sound)
	death_sound.global_position = global_position
	death_sound.play()
	death_sound.finished.connect(death_sound.queue_free)
	var poof := preload("res://mob/smoke_puff/smoke_puff.tscn").instantiate()
	get_tree().root.add_child(poof)
	poof.global_position = global_position
	queue_free()
