## Utils — small helper functions shared across scripts.
class_name Utils

## Returns sign of value as int (+1, 0, -1)
static func sign_int(val: float) -> int:
	return int(sign(val))

## Clamps a Vector2 inside a Rect2
static func clamp_in_rect(pos: Vector2, bounds: Rect2) -> Vector2:
	return Vector2(
		clampf(pos.x, bounds.position.x, bounds.position.x + bounds.size.x),
		clampf(pos.y, bounds.position.y, bounds.position.y + bounds.size.y)
	)

## Returns true if a node is valid and inside the scene tree
static func is_alive(node: Node) -> bool:
	return node != null and is_instance_valid(node) and not node.is_queued_for_deletion()
