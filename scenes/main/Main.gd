## Main entry point. Manages scene transitions between Menu, Play, GameOver.
extends Node

const MENU_SCENE     := preload("res://scenes/screens/Menu.tscn")
const LEVEL_SCENE    := preload("res://scenes/world/Level01.tscn")
const GAMEOVER_SCENE := preload("res://scenes/screens/GameOver.tscn")

var _current: Node = null

func _ready() -> void:
	GameManager.game_over.connect(_on_game_over)
	_show_menu()

func _show_menu() -> void:
	AudioManager.stop_music()
	var menu := MENU_SCENE.instantiate()
	_swap(menu)
	menu.start_requested.connect(_on_start)

func _show_play() -> void:
	GameManager.reset()
	_swap(LEVEL_SCENE.instantiate())  # Level01._ready() starts music

func _show_gameover() -> void:
	var go := GAMEOVER_SCENE.instantiate()
	_swap(go)
	go.restart_requested.connect(_on_restart)

func _swap(scene: Node) -> void:
	if _current:
		_current.queue_free()
	_current = scene
	add_child(_current)

func _on_start() -> void:
	_show_play()

func _on_game_over() -> void:
	AudioManager.fade_out_music(1.5)
	await get_tree().create_timer(1.5).timeout
	_show_gameover()

func _on_restart() -> void:
	_show_play()
