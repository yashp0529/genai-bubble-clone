## Level01 — single-screen arcade level.
## TileMap is VISUAL ONLY. Collision comes from StaticBody2D nodes built in code.
## (Runtime TileSet collision bodies don't activate reliably in _ready().)
extends Node2D

const ENEMY_SCENE  := preload("res://scenes/entities/enemies/Enemy.tscn")
const BUBBLE_SCENE := preload("res://scenes/entities/projectiles/Bubble.tscn")
const TILE_TEX     := preload("res://assets/sprites/tileset.png")
const TILE_SIZE    := 16

# Enemy spawn positions (world coords) — on the floor (y≈248) or platforms
const ENEMY_SPAWNS: Array = [
	Vector2(80,  248),
	Vector2(200, 248),
	Vector2(340, 248),
	Vector2(130, 185),
	Vector2(300, 185),
]

# Solid regions as Rect2(x, y, w, h) in pixel space.
# Tile grid: 30 cols × 17 rows, each tile = 16×16 px → 480×272 px.
# Floor   row 16 → y=256,  Ceiling row 0 → y=0
# Walls   col 0 → x=0,     col 29 → x=464
# Plat y=12 → y=192,  y=8 → y=128,  y=4 → y=64
const COLLISION_RECTS: Array = [
	Rect2(0,   256, 480, 16),   # floor
	Rect2(0,   0,   480, 16),   # ceiling
	Rect2(0,   0,   16,  272),  # left wall
	Rect2(464, 0,   16,  272),  # right wall
	Rect2(48,  192, 112, 16),   # platform y=12  left  (x=3..9)
	Rect2(320, 192, 112, 16),   # platform y=12  right (x=20..26)
	Rect2(160, 128, 160, 16),   # platform y=8   mid   (x=10..19)
	Rect2(48,  64,  112, 16),   # platform y=4   left  (x=3..9)
	Rect2(320, 64,  112, 16),   # platform y=4   right (x=20..26)
]

@onready var tile_map: TileMap = $TileMap
@onready var player: CharacterBody2D = $Player

var _enemies_alive: int = 0
var _level_cleared: bool = false

func _ready() -> void:
	_add_background()
	_build_visual_tilemap()
	_build_collision_bodies()
	player.bubble_scene = BUBBLE_SCENE
	_spawn_enemies()
	_add_clear_label()
	AudioManager.play_music()

func _add_background() -> void:
	## Render AI background image, then a dim overlay to keep gameplay readable.
	var vp  := get_viewport_rect().size
	var bg_sprite := Sprite2D.new()
	var bg_tex    := load("res://assets_ai/processed/background.png") as Texture2D
	if bg_tex:
		bg_sprite.texture  = bg_tex
		bg_sprite.position = vp / 2.0
		add_child(bg_sprite)
		move_child(bg_sprite, 0)
	# Dark tint overlay so tiles/sprites stay readable
	var overlay := ColorRect.new()
	overlay.color    = Color(0.0, 0.05, 0.12, 0.55)
	overlay.position = Vector2.ZERO
	overlay.size     = vp
	add_child(overlay)
	move_child(overlay, 1)

func _add_clear_label() -> void:
	pass  # wave clear banner now handled by HUD.show_wave_clear()

# ── Visual tiles (no physics layer — collision handled separately) ──────────

func _build_visual_tilemap() -> void:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(TILE_SIZE, TILE_SIZE)
	var source := TileSetAtlasSource.new()
	source.texture = TILE_TEX
	source.texture_region_size = Vector2i(TILE_SIZE, TILE_SIZE)
	source.create_tile(Vector2i(0, 0))
	ts.add_source(source, 0)
	tile_map.tile_set = ts
	_place_tiles()

func _place_tiles() -> void:
	var W := 30
	var H := 17
	for x in range(W):
		_put(x, 0);  _put(x, H - 1)
	for y in range(H):
		_put(0, y);  _put(W - 1, y)
	for x in range(3,  10): _put(x, 12)
	for x in range(20, 27): _put(x, 12)
	for x in range(10, 20): _put(x, 8)
	for x in range(3,  10): _put(x, 4)
	for x in range(20, 27): _put(x, 4)

func _put(col: int, row: int) -> void:
	tile_map.set_cell(0, Vector2i(col, row), 0, Vector2i(0, 0))

# ── Collision bodies (StaticBody2D + RectangleShape2D, layer 1) ─────────────

func _build_collision_bodies() -> void:
	for rect: Rect2 in COLLISION_RECTS:
		var body := StaticBody2D.new()
		body.collision_layer = 1
		body.collision_mask  = 0
		add_child(body)
		var cs := CollisionShape2D.new()
		var rs := RectangleShape2D.new()
		rs.size      = rect.size
		cs.shape     = rs
		cs.position  = rect.get_center()
		body.add_child(cs)

# ── Enemy spawning ──────────────────────────────────────────────────────────

func _spawn_enemies() -> void:
	_level_cleared = false
	_enemies_alive = 0
	for pos: Vector2 in ENEMY_SPAWNS:
		var e := ENEMY_SCENE.instantiate()
		add_child(e)
		e.global_position = pos
		e.tree_exiting.connect(_on_enemy_removed)
		_enemies_alive += 1

func _on_enemy_removed() -> void:
	_enemies_alive -= 1
	if _enemies_alive <= 0 and not _level_cleared:
		_level_cleared = true
		_on_level_clear()

func _on_level_clear() -> void:
	$HUD.show_wave_clear()
	AudioManager.play_sfx("wave_clear")
	GameManager.add_score(500)
	await get_tree().create_timer(2.5).timeout
	for b in get_tree().get_nodes_in_group("trapped_bubbles"):
		b.queue_free()
	_spawn_enemies()
