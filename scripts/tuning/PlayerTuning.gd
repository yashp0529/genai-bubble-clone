## PlayerTuning — exported tuning values for the Player.
## Instantiate as a .tres resource and assign to Player.tuning.
class_name PlayerTuning
extends Resource

@export var speed: float        = 100.0
@export var jump_velocity: float = -320.0
@export var gravity: float      = 800.0
@export var fire_cooldown: float = 0.35
@export var max_bubbles: int    = 6
@export var inv_duration: float = 2.0
