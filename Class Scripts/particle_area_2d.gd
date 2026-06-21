extends Area2D

class_name ParticleArea2D

var collider: CollisionShape2D

@export var particle_material: ParticleProcessMaterial
# Particle Colors
@export_enum("Gray", "Green", "Cyan", "Pink") var particle_color: String = "Gray":
	set(col):
		match col:
			"Gray":
				particle_color = "Gray"
				color_chosen = Color.GRAY
			"Green":
				particle_color = "Green"
				color_chosen = Color.GREEN
			"Cyan":
				particle_color = "Cyan"
				color_chosen = Color.CYAN
			"Pink":
				particle_color = "Pink"
				color_chosen = Color.PINK
var color_chosen: Color = Color.GRAY

var gpu_particles:=GPUParticles2D.new()


func _ready() -> void:
	for child in get_children():
		if is_instance_of(child, CollisionShape2D):
			collider=child
	
	particle_material.color=color_chosen
	if collider: # Set particle spawn area to collider size
		particle_material.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
		particle_material.emission_box_extents = Vector3(collider.shape.size.x/2.0, collider.shape.size.y/2.0, 0.0)
	gpu_particles.process_material=particle_material
	
