extends BuildingBase

@export var projectile_scene: PackedScene
@export var muzzle_velocity: float = 200.0


func _process(_delta):
	# Only the player's gun should follow the mouse
	# We check if our parent (the planet) is the player planet
	var planet = get_parent().get_parent().get_parent() # Slot -> SlotContainer -> Planet
	if planet.is_player:
		$Pivot.look_at(get_global_mouse_position())
		
		if Input.is_action_just_pressed("click"): # You'll need to define this in Input Map
			fire()

func fire():
	var proj = projectile_scene.instantiate()
	
	# Start at muzzle position
	proj.global_position = $Pivot/Muzzle.global_position
	
	# PHYSICS: Initial Velocity = Planet Velocity + (Muzzle Direction * Speed)
	var parent_planet = get_parent().get_parent().get_parent()
	var fire_direction = Vector2.RIGHT.rotated($Pivot.global_rotation)
	proj.velocity = parent_planet.velocity + (fire_direction * muzzle_velocity)
	
	# Add to the Projectiles container in Main
	get_tree().current_scene.get_node("Projectiles").add_child(proj)
