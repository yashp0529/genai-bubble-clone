## Global game state: score, lives, high score, signals.
## AutoLoad singleton "GameManager" — moved here from scripts/core/.
extends Node

signal score_changed(new_score: int)
signal lives_changed(new_lives: int)
signal game_over

var score: int = 0
var lives: int = 3
var high_score: int = 0

const SAVE_PATH := "user://save.cfg"

func _ready() -> void:
	_load_high_score()

# ── Public API ─────────────────────────────────────────────

func add_score(points: int) -> void:
	score += points
	if score > high_score:
		high_score = score
		_save_high_score()
	score_changed.emit(score)

func take_damage() -> void:
	lives -= 1
	lives_changed.emit(lives)
	if lives <= 0:
		game_over.emit()

func reset() -> void:
	score = 0
	lives = 3
	score_changed.emit(score)
	lives_changed.emit(lives)

# ── Persistence ─────────────────────────────────────────────

func _save_high_score() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("scores", "high_score", high_score)
	cfg.save(SAVE_PATH)

func _load_high_score() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		high_score = cfg.get_value("scores", "high_score", 0)
