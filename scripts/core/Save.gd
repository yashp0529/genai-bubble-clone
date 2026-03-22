## Save — high score persistence helper.
## Used internally by GameManager.
class_name Save

const SAVE_PATH := "user://save.cfg"

static func write_high_score(value: int) -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("scores", "high_score", value)
	cfg.save(SAVE_PATH)

static func read_high_score() -> int:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		return cfg.get_value("scores", "high_score", 0)
	return 0
