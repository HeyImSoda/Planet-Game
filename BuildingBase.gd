extends Area2D
class_name BuildingBase

@export var current_tier: int = 1
@export var max_health: float = 100.0
var health: float

func _ready():
	health = max_health

func upgrade():
	if current_tier < 3:
		current_tier += 1
		apply_tier_stats()

func apply_tier_stats():
	# Override this in inherited scenes (e.g., Railgun)
	pass
