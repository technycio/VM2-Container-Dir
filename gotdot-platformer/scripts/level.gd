extends Node2D

signal level_completed
signal player_died

var _coins_remaining: int = 0

@onready var _player: Player = $Player
@onready var _hud_label: Label = $CanvasLayer/HUD/MarginContainer/VBoxContainer/Message
@onready var _counter_label: Label = $CanvasLayer/HUD/MarginContainer/VBoxContainer/Counters

func _ready() -> void:
    _player.died.connect(_on_player_died)
    _coins_remaining = _connect_collectibles()
    _update_hud()

func _connect_collectibles() -> int:
    var count := 0
    for node in get_tree().get_nodes_in_group("collectibles"):
        node.collected.connect(_on_collectible_collected)
        count += 1
    return count

func _on_collectible_collected() -> void:
    _coins_remaining = max(_coins_remaining - 1, 0)
    _update_hud()
    if _coins_remaining == 0:
        _hud_label.text = "You win! Press R to play again."
        emit_signal("level_completed")

func _on_player_died() -> void:
    emit_signal("player_died")

func _update_hud() -> void:
    _counter_label.text = "Coins left: %d" % _coins_remaining
    if _coins_remaining > 0:
        _hud_label.text = "Collect every coin. R to restart."
