## Player — CharacterBody2D with run, jump, shoot, and pop mechanics.
extends CharacterBody2D

const SPEED        := 100.0
const JUMP_VEL     := -320.0
const GRAVITY      := 800.0
const FIRE_COOLDOWN := 0.35
const MAX_BUBBLES  := 6

@export var bubble_scene: PackedScene

@onready var sprite:     Sprite2D   = $Sprite2D
@onready var fire_timer: Timer      = $FireTimer
@onready var pop_area:   Area2D     = $PopArea

var facing: int = 1
var _bubble_count: int = 0
var _inv: bool  = false
var _inv_t: float = 0.0

func _ready() -> void:
	add_to_group("player")
	fire_timer.wait_time  = FIRE_COOLDOWN
	fire_timer.one_shot   = true
	pop_area.area_entered.connect(_on_pop_area_entered)

func _physics_process(delta: float) -> void:
	# Gravity
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	# Horizontal
	var dir := Input.get_axis("move_left", "move_right")
	velocity.x = dir * SPEED
	if dir != 0:
		facing = int(sign(dir))
		sprite.flip_h = facing < 0

	# Jump
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VEL
		AudioManager.play_sfx("jump")

	move_and_slide()

	# Shoot
	if Input.is_action_just_pressed("fire") \
			and fire_timer.is_stopped() \
			and _bubble_count < MAX_BUBBLES:
		_shoot()

	# Invincibility blink
	if _inv:
		_inv_t -= delta
		sprite.visible = fmod(_inv_t, 0.2) > 0.1
		if _inv_t <= 0.0:
			_inv = false
			sprite.visible = true

func _shoot() -> void:
	if not bubble_scene:
		return
	var b := bubble_scene.instantiate()
	get_parent().add_child(b)
	b.global_position = global_position + Vector2(facing * 12.0, 0.0)
	b.dir = facing
	b.tree_exited.connect(func(): _bubble_count = maxi(0, _bubble_count - 1))
	_bubble_count += 1
	fire_timer.start()
	AudioManager.play_sfx("fire")

func _on_pop_area_entered(area: Area2D) -> void:
	if area.is_in_group("trapped_bubbles"):
		area.pop()

## Called by enemies when they make contact.
func hit() -> void:
	if _inv:
		return
	GameManager.take_damage()
	AudioManager.play_sfx("hit")
	_inv   = true
	_inv_t = 2.0
