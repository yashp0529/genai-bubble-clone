## Enemy — CharacterBody2D with patrol AI and three states.
## ACTIVE: patrols, harms player.
## TRAPPED: frozen, carried by bubble.
## ENRAGED (bonus): freed from bubble, faster, red — still harms player.
extends CharacterBody2D

enum State { ACTIVE, TRAPPED, ENRAGED }

const GRAVITY       := 800.0
const BASE_SPEED    := 55.0
const ENRAGED_MULT  := 2.2

## Y below which we consider it "ceiling area" — destroy + respawn instead of walking there
const CEILING_Y_LIMIT := 30.0

@onready var sprite:    Sprite2D  = $Sprite2D
@onready var harm_area: Area2D    = $HarmArea
@onready var ledge:     RayCast2D = $LedgeDetector

var state: State  = State.ACTIVE
var dir: int      = 1
var speed: float  = BASE_SPEED

func _ready() -> void:
	add_to_group("enemies")
	dir = 1 if randf() > 0.5 else -1
	harm_area.body_entered.connect(_on_harm_body)
	_update_ledge()

func _physics_process(delta: float) -> void:
	match state:
		State.ACTIVE, State.ENRAGED:
			_patrol(delta)
		State.TRAPPED:
			pass  # position driven by Bubble._physics_process

func _patrol(delta: float) -> void:
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	velocity.x = dir * speed
	move_and_slide()
	sprite.flip_h = dir < 0

	# ── Ceiling guard: if enemy ends up near the top, destroy it ───
	if global_position.y < CEILING_Y_LIMIT:
		queue_free()
		return

	# Turn at wall
	if is_on_wall():
		_flip()
		return
	# Turn at ledge (no floor ahead)
	if is_on_floor() and not ledge.is_colliding():
		_flip()

func _flip() -> void:
	dir *= -1
	_update_ledge()

func _update_ledge() -> void:
	ledge.target_position = Vector2(dir * 10.0, 20.0)

# ── Called by Bubble ────────────────────────────────────────

func become_trapped(_bubble: Node) -> void:
	state = State.TRAPPED
	velocity = Vector2.ZERO
	set_collision_layer_value(4, false)
	set_collision_mask_value(1, false)
	harm_area.monitoring  = false
	harm_area.monitorable = false
	remove_from_group("enemies")

func become_enraged() -> void:
	state = State.ENRAGED
	speed = BASE_SPEED * ENRAGED_MULT
	sprite.modulate = Color(1.6, 0.2, 0.2)
	set_collision_layer_value(4, true)
	set_collision_mask_value(1, true)
	harm_area.monitoring  = true
	harm_area.monitorable = true
	add_to_group("enemies")

# ── Harm on contact ─────────────────────────────────────────

func _on_harm_body(body: Node) -> void:
	if body.has_method("hit"):
		body.hit()
