extends CharacterBody2D

@export var mass: float = 1.0
@export var damage_radius: float = 30.0
@export var impact_force: float = 50.0 # Force applied to planet velocity

func _ready():
	GravityManager.register_projectile(self)

func _physics_process(delta: float):
	# move_and_collide returns a KinematicCollision2D object on hit
	var collision = move_and_collide(velocity * delta)
	
	if collision:
		_on_impact(collision)

func _on_impact(collision: KinematicCollision2D):
	var target = collision.get_collider()
	
	if target.has_method("take_damage"):
		# 1. Physics: Apply impulse to the planet (F = ma is handled in GravityManager, 
		# so we just add to its velocity directly: v = p/m)
		var impulse = velocity.normalized() * impact_force
		target.velocity += impulse / target.mass
		
		# 2. Damage: Remove a chunk from the polygon
		target.take_damage(collision.get_position(), damage_radius)
		
		# 3. Game Logic: Knock it out of orbit if it was locked
		if target.has_method("unlock_to_free_physics"):
			target.unlock_to_free_physics()
	
	# Clean up
	GravityManager.unregister_projectile(self)
	queue_free()
func _process(_delta):
	# This will draw a line in the editor/game showing the direction of velocity
	queue_redraw()

func _draw():
	draw_line(Vector2.ZERO, velocity.normalized() * 50, Color.RED, 2.0)
