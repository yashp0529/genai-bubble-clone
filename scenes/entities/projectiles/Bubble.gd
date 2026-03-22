## Bubble projectile — Area2D.
## States: TRAVELING (horizontal) → FLOATING (drift up) → TRAPPED (carries enemy).
## Bonus: rage timer — if not popped in time, enemy escapes as ENRAGED.
extends Area2D

signal popped

enum State { TRAVELING, FLOATING, TRAPPED }

@export var horiz_speed:    float = 130.0
@export var float_speed:    float = -35.0
@export var lifetime:       float = 6.0
@export var horiz_duration: float = 0.9
@export var rage_duration:  float = 4.0

@onready var sprite:        Sprite2D = $Sprite2D
@onready var lifetime_timer: Timer   = $LifetimeTimer
@onready var horiz_timer:    Timer   = $HorizTimer
@onready var rage_timer:     Timer   = $RageTimer

var dir: int = 1
var state: State = State.TRAVELING
var trapped_enemy: Node = null
var _wobble: float = 0.0

func _ready() -> void:
	# Timers
	_setup_timer(lifetime_timer, lifetime, _on_lifetime_timeout)
	_setup_timer(horiz_timer,    horiz_duration, _on_horiz_done)
	_setup_timer(rage_timer,     rage_duration, _on_rage_timeout)
	lifetime_timer.start()
	horiz_timer.start()

	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)

func _setup_timer(t: Timer, wait: float, cb: Callable) -> void:
	t.wait_time = wait
	t.one_shot  = true
	t.timeout.connect(cb)

func _physics_process(delta: float) -> void:
	_wobble += delta
	var vp_w: float = get_viewport_rect().size.x
	match state:
		State.TRAVELING:
			position.x += dir * horiz_speed * delta
			position.x = clampf(position.x, 8.0, vp_w - 8.0)
		State.FLOATING, State.TRAPPED:
			var spd := float_speed if state == State.FLOATING else float_speed * 0.6
			position.y += spd * delta
			position.x += sin(_wobble * 2.0) * 18.0 * delta
			position.x = clampf(position.x, 8.0, vp_w - 8.0)
			if position.y < -16.0:
				if state == State.TRAPPED:
					_release_enemy()
				else:
					queue_free()
				return
			if state == State.TRAPPED and trapped_enemy and is_instance_valid(trapped_enemy):
				trapped_enemy.global_position = global_position

func _on_horiz_done() -> void:
	if state == State.TRAVELING:
		state = State.FLOATING

func _on_body_entered(body: Node) -> void:
	if state == State.TRAPPED:
		return
	# Enemy CharacterBody2D enters the bubble → trap it
	if body.is_in_group("enemies") and body.has_method("become_trapped"):
		_trap(body)
		return
	# Wall / StaticBody2D → stop horizontal travel and start floating
	if state == State.TRAVELING:
		state = State.FLOATING
		horiz_timer.stop()

func _on_area_entered(area: Area2D) -> void:
	if state == State.TRAPPED:
		return
	var enemy := area.get_parent()
	if enemy and enemy.is_in_group("enemies") and enemy.has_method("become_trapped"):
		_trap(enemy)

func _trap(enemy: Node) -> void:
	trapped_enemy = enemy
	enemy.become_trapped(self)
	state = State.TRAPPED
	add_to_group("trapped_bubbles")
	sprite.modulate = Color(1.0, 0.85, 0.2)   # golden tint = trapped
	horiz_timer.stop()
	lifetime_timer.stop()
	rage_timer.start()

func pop() -> void:
	if state != State.TRAPPED:
		return
	GameManager.add_score(Constants.SCORE_PER_ENEMY)
	AudioManager.play_sfx("pop")
	popped.emit()
	if trapped_enemy and is_instance_valid(trapped_enemy):
		trapped_enemy.queue_free()
	queue_free()

func _on_lifetime_timeout() -> void:
	queue_free()

func _on_rage_timeout() -> void:
	_release_enemy()

func _release_enemy() -> void:
	if trapped_enemy and is_instance_valid(trapped_enemy):
		trapped_enemy.become_enraged()
		trapped_enemy = null
	queue_free()
