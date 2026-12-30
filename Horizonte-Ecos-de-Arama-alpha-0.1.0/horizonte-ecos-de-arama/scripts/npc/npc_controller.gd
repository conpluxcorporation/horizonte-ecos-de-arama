extends CharacterBody3D

@export var npc_id: String = "mara"
@export var display_name: String = "Mara"
@export var walk_speed: float = 1.45

var _waypoints: Array[Vector3] = []
var _waypoint_index := 0
var _wait_timer := 0.0
var _gravity := float(ProjectSettings.get_setting("physics/3d/default_gravity"))

func _ready() -> void:
    add_to_group("npcs")
    _waypoints = [global_position + Vector3(2.5, 0, 1.5), global_position + Vector3(-2.0, 0, 2.0), global_position + Vector3(-1.0, 0, -2.0)]

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= _gravity * delta
    var player := get_tree().get_first_node_in_group("player") as Node3D
    var close_to_player := player != null and global_position.distance_to(player.global_position) < 7.0
    if get_tree().paused or close_to_player:
        velocity.x = move_toward(velocity.x, 0.0, 8.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, 8.0 * delta)
        if close_to_player and player != null:
            var flat_target := Vector3(player.global_position.x, global_position.y, player.global_position.z)
            if global_position.distance_squared_to(flat_target) > 0.2:
                look_at(flat_target, Vector3.UP)
    else:
        _wait_timer -= delta
        if _wait_timer <= 0.0 and not _waypoints.is_empty():
            var target := _waypoints[_waypoint_index]
            var offset := target - global_position
            offset.y = 0.0
            if offset.length() < 0.7:
                _waypoint_index = (_waypoint_index + 1) % _waypoints.size()
                _wait_timer = 1.2
            else:
                var direction := offset.normalized()
                velocity.x = direction.x * walk_speed
                velocity.z = direction.z * walk_speed
                look_at(Vector3(target.x, global_position.y, target.z), Vector3.UP)
    move_and_slide()

func interact(_player: Node) -> void:
    MissionSystem.talk_to_npc(npc_id)
