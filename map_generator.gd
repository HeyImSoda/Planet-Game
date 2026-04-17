extends Node2D

# Link the Planet scene here by dragging the file into the export slot in the Inspector
@export var planet_scene: PackedScene 
@export var planet_container: Node2D

@export var railgun_scene: PackedScene

func _ready():
	# Create a central Sun
	var sun = spawn_planet(Vector2.ZERO, 10000, 150, Vector2.ZERO)
	sun.modulate = Color(1, 0.8, 0.2) # Make it yellow
	sun.mode = sun.MovementMode.STATIC
	# Create a few orbiting planets
	#create_orbiting_planet(sun, 600, 500, 40)
	#create_orbiting_planet(sun, 1200, 800, 60)
	
	# Player creation:
	var p1 = spawn_planet(Vector2(600, 0), 500, 50, Vector2(0, 90))
	p1.is_player = true
	p1.name = "PlayerPlanet"
	p1.mode = p1.MovementMode.LOCKED_ORBIT
	p1.call_deferred("attach_building", railgun_scene, 0)
	
	var target = spawn_planet(Vector2(-700, 0), 400, 60, Vector2(0, -85))
	target.name = "TargetPlanet"

func spawn_planet(pos: Vector2, mass: float, radius: float, initial_vel: Vector2) -> CharacterBody2D:
	var new_planet = planet_scene.instantiate()
	
	# Set the properties BEFORE adding to the tree
	new_planet.global_position = pos
	new_planet.mass = mass
	new_planet.radius = radius
	new_planet.initial_velocity = initial_vel
	
	# Add it to the 'Planets' container in Main
	planet_container.add_child(new_planet)
	return new_planet

func create_orbiting_planet(center_body, distance, mass, radius):
	# 1. Calculate Position (placed on the X axis relative to center)
	var pos = center_body.global_position + Vector2(distance, 0)
	
	# 2. Calculate Circular Orbital Velocity: v = sqrt( (G * M_center) / r )
	# We use GravityManager.G because that's our simulation constant
	var orbital_v_mag = sqrt((GravityManager.G * center_body.mass) / distance)
	
	# 3. Velocity vector must be perpendicular to the displacement vector (Tangential)
	var velocity = Vector2(0, orbital_v_mag)
	
	spawn_planet(pos, mass, radius, velocity)
