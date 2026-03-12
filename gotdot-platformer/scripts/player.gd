class_name Player
extends CharacterBody2D

signal died

@export var speed: float = 240.0
@export var jump_velocity: float = -420.0
@export var gravity: float = 1100.0
@export var fall_limit: float = 900.0

func _physics_process(delta: float) -> void:
    var direction := Input.get_axis("move_left", "move_right")
    velocity.x = direction * speed

    if not is_on_floor():
        velocity.y += gravity * delta
    elif velocity.y > 0.0:
        velocity.y = 0.0

    if Input.is_action_just_pressed("jump") and is_on_floor():
        velocity.y = jump_velocity

    velocity = move_and_slide()

    if global_position.y > fall_limit:
        emit_signal("died")

func bounce() -> void:
    velocity.y = jump_velocity * 0.6
