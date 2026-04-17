extends Node

const G: float = 500.0 

var massive_bodies: Array[CharacterBody2D] = []
var projectiles: Array[Node2D] = []

func register_massive(body: CharacterBody2D):
	if not massive_bodies.has(body):
		massive_bodies.append(body)

func unregister_massive(body: CharacterBody2D):
	massive_bodies.erase(body)

func register_projectile(body: Node2D):
	projectiles.append(body)

func unregister_projectile(body: Node2D):
	projectiles.erase(body)

func _physics_process(delta: float):
	# 1. N-Body Gravity for Planets
	for i in range(massive_bodies.size()):
		for j in range(i + 1, massive_bodies.size()):
			_apply_gravity(massive_bodies[i], massive_bodies[j], delta)

	# 2. Gravity on Projectiles
	for p in projectiles:
		#print("Processing gravity for: ", p.name)
		for m in massive_bodies:
			_apply_gravity_to_small(m, p, delta)

func _apply_gravity(a, b, delta):
	var diff = b.global_position - a.global_position
	var r2 = diff.length_squared()
	if r2 < 400: return 
	
	var force_mag = (G * a.mass * b.mass) / r2
	var force_vec = diff.normalized() * force_mag
	
	# Only update velocity if the body isn't static
	if a.mode != a.MovementMode.STATIC:
		a.velocity += (force_vec / a.mass) * delta
		
	if b.mode != b.MovementMode.STATIC:
		b.velocity -= (force_vec / b.mass) * delta

func _apply_gravity_to_small(massive, small, delta):
	var diff = massive.global_position - small.global_position
	var r2 = diff.length_squared()
	if r2 < pow(massive.radius, 2): return
	
	var accel_mag = (G * massive.mass) / r2
	small.velocity += diff.normalized() * accel_mag * delta
