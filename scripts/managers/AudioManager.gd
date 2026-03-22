## AudioManager — autoload singleton that owns all audio players.
## Called from Player, Bubble, Level01, and Main.
extends Node

# ── Paths ───────────────────────────────────────────────────────────────────
const _SFX := {
	"jump":       "res://assets_ai/processed/audio/sfx_jump.ogg",
	"fire":       "res://assets_ai/processed/audio/sfx_fire.ogg",
	"pop":        "res://assets_ai/processed/audio/sfx_pop.ogg",
	"hit":        "res://assets_ai/processed/audio/sfx_hit.ogg",
	"wave_clear": "res://assets_ai/processed/audio/sfx_wave_clear.ogg",
}
const MUSIC_PATH := "res://assets_ai/processed/audio/music_theme.ogg"
const MUSIC_VOL  := -8.0
const SFX_VOL    := -2.0

# ── Nodes ────────────────────────────────────────────────────────────────────
var _music: AudioStreamPlayer
var _sfx: Dictionary = {}

func _ready() -> void:
	_music = AudioStreamPlayer.new()
	_music.name      = "MusicPlayer"
	_music.volume_db = MUSIC_VOL
	add_child(_music)
	var mus := _load_ogg(MUSIC_PATH, true)
	if mus:
		_music.stream = mus

	for key: String in _SFX:
		var p := AudioStreamPlayer.new()
		p.name      = "SFX_" + key
		p.volume_db = SFX_VOL
		add_child(p)
		var s := _load_ogg(_SFX[key], false)
		if s:
			p.stream = s
		_sfx[key] = p

# ── Public API ───────────────────────────────────────────────────────────────

func play_sfx(key: String) -> void:
	if _sfx.has(key) and _sfx[key].stream:
		_sfx[key].play()

func play_music() -> void:
	if _music.stream and not _music.playing:
		_music.play()

func stop_music() -> void:
	_music.stop()

func fade_out_music(duration: float = 1.0) -> void:
	if not _music.playing:
		return
	var tw := create_tween()
	tw.tween_property(_music, "volume_db", -80.0, duration)
	tw.finished.connect(func():
		_music.stop()
		_music.volume_db = MUSIC_VOL
	)

# ── Helper ───────────────────────────────────────────────────────────────────

func _load_ogg(path: String, loop: bool) -> AudioStream:
	if not ResourceLoader.exists(path):
		push_warning("AudioManager: missing file: " + path)
		return null
	var stream := ResourceLoader.load(path) as AudioStreamOggVorbis
	if stream:
		stream.loop = loop
	return stream
