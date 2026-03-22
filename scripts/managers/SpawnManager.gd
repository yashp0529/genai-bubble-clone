## SpawnManager — handles enemy/item spawning (stub).
## Currently Level01.gd spawns directly; this is a placeholder for pooling.
extends Node

func spawn_enemy(scene: PackedScene, pos: Vector2, parent: Node) -> Node:
	var e := scene.instantiate()
	parent.add_child(e)
	e.global_position = pos
	return e
