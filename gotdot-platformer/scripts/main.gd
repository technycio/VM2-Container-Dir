extends Node

@onready var _level_scene: PackedScene = preload("res://scenes/Level.tscn")

func _ready() -> void:
    _ensure_input_actions()
    _attach_level(get_node("Level"))

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("restart"):
        _restart_level()

func _ensure_input_actions() -> void:
    var inputs := {
        "move_left": [Key.A, Key.LEFT],
        "move_right": [Key.D, Key.RIGHT],
        "jump": [Key.SPACE, Key.UP],
        "restart": [Key.R]
    }

    for action in inputs.keys():
        if not InputMap.has_action(action):
            InputMap.add_action(action)
        for keycode in inputs[action]:
            var input_event := InputEventKey.new()
            input_event.physical_keycode = keycode
            if not InputMap.action_has_event(action, input_event):
                InputMap.action_add_event(action, input_event)

func _attach_level(level: Node) -> void:
    level.connect("level_completed", Callable(self, "_on_level_completed"))
    level.connect("player_died", Callable(self, "_on_player_died"))

func _restart_level() -> void:
    var current_level := get_node("Level")
    current_level.queue_free()

    var new_level := _level_scene.instantiate()
    new_level.name = "Level"
    add_child(new_level)
    _attach_level(new_level)

func _on_level_completed() -> void:
    print("Level complete! Press R to restart.")

func _on_player_died() -> void:
    print("You fell! Restarting level...")
    _restart_level()
