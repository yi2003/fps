extends Node3D

@export var fire_rate: float = 0.15
@export var spread_angle: float = 2.0
@export var bullet_speed: float = 20.0

var can_shoot: bool = true

@onready var shoot_sound: AudioStreamPlayer3D = $ShootSound
@onready var muzzle: Marker3D = $Muzzle


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			if can_shoot:
				shoot()


func shoot() -> void:
	can_shoot = false

	var bullet := Area3D.new()
	bullet.collision_layer = 4
	bullet.collision_mask = 2

	var sphere := MeshInstance3D.new()
	sphere.name = "Mesh"
	var sm := SphereMesh.new()
	sm.radius = 0.3
	sm.height = 0.6
	sphere.mesh = sm

	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1, 0.3, 0, 1)
	mat.emission_enabled = true
	mat.emission = Color(1, 0.5, 0, 1)
	mat.emission_energy_multiplier = 4.0
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sphere.material_override = mat
	bullet.add_child(sphere)

	var coll_shape := CollisionShape3D.new()
	var sphere_shape := SphereShape3D.new()
	sphere_shape.radius = 0.3
	coll_shape.shape = sphere_shape
	bullet.add_child(coll_shape)

	var script := GDScript.new()
	script.source_code = """extends Area3D

var speed: float = %s
var damage: int = 1
var lifetime: float = 5.0

func _ready() -> void:
	body_entered.connect(_on_hit)

func _process(delta: float) -> void:
	position += -global_transform.basis.z * speed * delta
	lifetime -= delta
	if lifetime <= 0:
		queue_free()

func _on_hit(body: Node3D) -> void:
	if body.is_in_group("mob"):
		if body.has_method("take_damage"):
			body.take_damage(damage)
	queue_free()
""" % bullet_speed
	script.reload()
	bullet.set_script(script)

	get_tree().current_scene.add_child(bullet)

	var camera := get_viewport().get_camera_3d()
	bullet.global_position = camera.global_position + camera.global_transform.basis * Vector3(0, 0, -2)
	bullet.global_transform.basis = camera.global_transform.basis

	var spread := Vector3(
		randf_range(-spread_angle, spread_angle),
		randf_range(-spread_angle, spread_angle),
		0
	)
	bullet.rotation_degrees += spread

	shoot_sound.play()

	await get_tree().create_timer(fire_rate).timeout
	can_shoot = true
