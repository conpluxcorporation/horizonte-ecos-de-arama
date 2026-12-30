extends CharacterBody3D

@export var walk_speed: float = 4.2
@export var sprint_speed: float = 6.8
@export var crouch_speed: float = 2.2
@export var acceleration: float = 18.0
@export var jump_velocity: float = 5.2

@onready var camera_pivot: Node3D = $CameraPivot
@onready var interact_ray: RayCast3D = $CameraPivot/SpringArm3D/Camera3D/InteractRay
@onready var visual: MeshInstance3D = $Visual

var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))
var _is_crouching := false

func _ready() -> void:
    add_to_group("player")
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    camera_pivot.rotation.x = deg_to_rad(-10.0)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        rotate_y(-event.relative.x * GameState.mouse_sensitivity)
        camera_pivot.rotate_x(-event.relative.y * GameState.mouse_sensitivity)
        camera_pivot.rotation.x = clampf(camera_pivot.rotation.x, deg_to_rad(-65.0), deg_to_rad(35.0))
    if event.is_action_pressed("interact"):
        _interact()

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= gravity * delta
    elif Input.is_action_just_pressed("jump") and not get_tree().paused:
        velocity.y = jump_velocity

    _is_crouching = Input.is_action_pressed("crouch")
    var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var direction := (global_transform.basis * Vector3(input_vector.x, 0.0, input_vector.y)).normalized()
    var speed := crouch_speed if _is_crouching else (sprint_speed if Input.is_action_pressed("sprint") else walk_speed)
    if get_tree().paused:
        direction = Vector3.ZERO
    var target_velocity := direction * speed
    velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
    velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)
    move_and_slide()

    if direction.length_squared() > 0.01:
        visual.rotation.y = lerp_angle(visual.rotation.y, 0.0, delta * 8.0)

func _interact() -> void:
    if get_tree().paused:
        return
    interact_ray.force_raycast_update()
    if not interact_ray.is_colliding():
        GameState.notify("Não há nada para interagir por aqui.", 1.7)
        return
    var target := interact_ray.get_collider()
    if target != null and target.has_method("interact"):
        target.interact(self)
    else:
        GameState.notify("Este objeto não pode ser usado agora.", 1.7)
