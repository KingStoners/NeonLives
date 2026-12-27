
extends CharacterBody3D

@export var move_speed: float = 5.0
@export var acceleration: float = 12.0
@export var rotation_speed: float = 8.0
@export var jump_velocity: float = 4.5

@onready var camera_pivot = $CameraPivot

var gravity: float = 9.8

func _ready():
    gravity = ProjectSettings.get_setting(
        "physics/3d/default_gravity"
    )

func _physics_process(delta):
    var input_vector = Input.get_vector(
        "move_left",
        "move_right",
        "move_forward",
        "move_back"
    )

    var direction = Vector3(
        input_vector.x,
        0,
        input_vector.y
    )

    direction = camera_pivot.global_basis * direction
    direction.y = 0
    direction = direction.normalized()

    if direction.length() > 0.01:
        var target_angle = atan2(
            direction.x,
            direction.z
        )

        rotation.y = lerp_angle(
            rotation.y,
            target_angle,
            rotation_speed * delta
        )

    var target_velocity = direction * move_speed

    velocity.x = move_toward(
        velocity.x,
        target_velocity.x,
        acceleration * delta
    )

    velocity.z = move_toward(
        velocity.z,
        target_velocity.z,
        acceleration * delta
    )

    if not is_on_floor():
        velocity.y -= gravity * delta

    if Input.is_action_just_pressed("ui_accept") and is_on_floor():
        velocity.y = jump_velocity

    move_and_slide()
