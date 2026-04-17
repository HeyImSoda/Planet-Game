extends CharacterBody2D

enum MovementMode {
	STATIC,       # Never moves (The Sun)
	LOCKED_ORBIT, # Constrained to a radius, but can speed up/down
	FREE_PHYSICS  # Full N-Body Newtonian movement
}

@export var mass: float = 1000.0
@export var radius: float = 100.0
@export var slot_count: int = 4
@export var planet_tier: int = 1
@export var initial_velocity: Vector2 = Vector2.ZERO
@export var mode: MovementMode = MovementMode.FREE_PHYSICS
@export var is_player: bool = false

var orbit_center_node: Node2D = null
var locked_radius: float = 0.0


func _ready():
	velocity = initial_velocity
	GravityManager.register_massive(self)
	_generate_circular_planet()
	_setup_slots()
	if mode == MovementMode.LOCKED_ORBIT:
		_setup_orbit_lock()
	
func _setup_orbit_lock():
	# Find the sun (or whatever is static)
	for body in GravityManager.massive_bodies:
		if body != self and body.mode == MovementMode.STATIC:
			orbit_center_node = body
			locked_radius = global_position.distance_to(body.global_position)
			break

func _generate_circular_planet():
	var points = PackedVector2Array()
	var segments = 64 # Smoothness of the circle
	for i in range(segments):
		var angle = (i * 2 * PI) / segments
		points.append(Vector2(cos(angle), sin(angle)) * radius)
	
	$Polygon2D.polygon = points
	$CollisionPolygon2D.polygon = points

func _setup_slots():
	for i in range(slot_count):
		var angle = (i * 2 * PI) / slot_count
		var slot_pos = Vector2(cos(angle), sin(angle)) * radius
		var marker = Marker2D.new()
		$SlotContainer.add_child(marker)
		marker.position = slot_pos
		marker.rotation = angle # Orient buildings "up" away from center

func _physics_process(delta: float):
	# The GravityManager has already modified our 'velocity' 
	# in its own _physics_process. Now we apply it:
	if mode == MovementMode.STATIC:
		velocity = Vector2.ZERO
		return

	if mode == MovementMode.LOCKED_ORBIT and orbit_center_node:
		_apply_orbital_constraint()

	# Move the planet based on velocity calculated by GravityManager
	var collision = move_and_collide(velocity * delta)
	
	if collision:
		_handle_collision(collision)

func _apply_orbital_constraint():
	# 1. Force the position to stay exactly at the locked radius
	var direction_to_center = (global_position - orbit_center_node.global_position).normalized()
	global_position = orbit_center_node.global_position + (direction_to_center * locked_radius)
	
	# 2. Constrain velocity to the tangent
	# The tangent is perpendicular to the radial vector
	var tangent = Vector2(-direction_to_center.y, direction_to_center.x)
	
	# Project the current velocity onto the tangent (Dot Product)
	# This removes any radial velocity, keeping the orbit perfectly circular
	var tangential_speed = velocity.dot(tangent)
	velocity = tangent * tangential_speed

func _handle_collision(collision: KinematicCollision2D):
	var collider = collision.get_collider()
	
	if collider is CharacterBody2D:
		# Physics Major approach: 2D Elastic Collision
		# Simplified bounce: Reflect velocity across the collision normal
		var normal = collision.get_normal()
		
		# Calculate the relative velocity
		var relative_velocity = velocity - collider.velocity
		
		# If they are already moving apart, don't bounce (prevents sticking)
		if relative_velocity.dot(normal) > 0: return

		# Coefficient of Restitution (0 = plastic, 1 = perfectly elastic)
		var e = 0.8 
		
		# Impulse scalar formula: j = -(1+e)(v_rel . n) / (1/ma + 1/mb)
		var j = -(1.0 + e) * relative_velocity.dot(normal)
		j /= (1.0 / mass + 1.0 / collider.mass)
		
		var impulse = j * normal
		
		# Apply the bounce
		velocity += impulse / mass
		
		# If the other object is also a planet/physics object, push it back
		if collider.has_method("apply_impulse_external"):
			collider.apply_impulse_external(-impulse)

		# Knock both out of orbit lock
		unlock_to_free_physics()
		if collider.has_method("unlock_to_free_physics"):
			collider.unlock_to_free_physics()

# Helper for the other planet to receive the bounce force
func apply_impulse_external(impulse_vector: Vector2):
	velocity += impulse_vector / mass
	

func unlock_to_free_physics():
	if mode != MovementMode.STATIC:
		if mode != MovementMode.FREE_PHYSICS:
			mode = MovementMode.FREE_PHYSICS
			print(name, " has been knocked out of orbit!")

func attach_building(building_scene: PackedScene, slot_index: int):
	var slots = $SlotContainer.get_children()
	if slot_index < slots.size():
		var new_bld = building_scene.instantiate()
		slots[slot_index].add_child(new_bld)

# DESTRUCTION LOGIC
func take_damage(impact_point: Vector2, damage_radius: float):
	# Convert global impact point to local planet coordinates
	var local_impact = to_local(impact_point)
	
	# Create a "clip" polygon (the chunk being removed)
	var clip_points = PackedVector2Array()
	for i in range(12):
		var angle = (i * 2 * PI) / 12
		clip_points.append(local_impact + Vector2(cos(angle), sin(angle)) * damage_radius)
	
	# Use Godot's Geometry engine to subtract the clip from the planet
	var result = Geometry2D.clip_polygons($Polygon2D.polygon, clip_points)
	
	if result.size() > 0:
		# Update visuals and collision
		$Polygon2D.polygon = result[0]
		$CollisionPolygon2D.set_deferred("polygon", result[0])
