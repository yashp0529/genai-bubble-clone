## PopFX — simple pop visual effect using a GPUParticles2D or AnimatedSprite2D.
## Spawned when a trapped bubble is popped.
extends Node2D

@export var lifetime: float = 0.4

func _ready() -> void:
	# Emit coloured circles outward and then self-destruct.
	await get_tree().create_timer(lifetime).timeout
	queue_free()
