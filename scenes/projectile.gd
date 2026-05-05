extends Area3D

var speed: float = 8.0
var damage: int = 1
var lifetime: float = 5.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_create_bullet_mesh()


func _create_bullet_mesh() -> void:
	var sphere := MeshInstance3D.new()
	sphere.name = "BulletSphere"
	var sm := SphereMesh.new()
	sm.radius = 0.5
	sm.height = 1.0
	sphere.mesh = sm

	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1, 0.3, 0.05, 1)
	mat.emission_enabled = true
	mat.emission = Color(1, 0.6, 0, 1)
	mat.emission_energy_multiplier = 5.0
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sphere.material_override = mat
	add_child(sphere)

	var light := OmniLight3D.new()
	light.light_color = Color(1, 0.5, 0, 1)
	light.light_energy = 2.0
	light.omni_range = 3.0
	add_child(light)


func _process(delta: float) -> void:
	position += -global_transform.basis.z * speed * delta
	lifetime -= delta
	if lifetime <= 0:
		queue_free()


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("mob"):
		if body.has_method("take_damage"):
			body.take_damage(damage)
	queue_free()
