class_name Collectible
extends Area2D

signal collected

@export var bob_height: float = 6.0
@export var bob_duration: float = 0.8

func _ready() -> void:
    body_entered.connect(_on_body_entered)
    set_process(false)
    _start_bobbing()

func _on_body_entered(body: Node) -> void:
    if body is Player:
        emit_signal("collected")
        if body.has_method("bounce"):
            body.bounce()
        queue_free()

func _start_bobbing() -> void:
    var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    tween.set_loops()
    tween.tween_property(self, "position:y", position.y - bob_height, bob_duration)
    tween.tween_property(self, "position:y", position.y, bob_duration)
