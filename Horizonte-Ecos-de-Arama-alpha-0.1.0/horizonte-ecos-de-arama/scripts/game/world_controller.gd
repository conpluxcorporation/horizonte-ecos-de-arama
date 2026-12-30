extends Node3D

const PLAYER_SCENE := preload("res://scenes/player.tscn")
const NPC_SCENE := preload("res://scenes/npc.tscn")
const COLLECTIBLE_SCENE := preload("res://scenes/collectible.tscn")
const VENDOR_SCENE := preload("res://scenes/vendor.tscn")
const HUD_SCENE := preload("res://scenes/hud.tscn")

var _sun: DirectionalLight3D
var _environment: Environment
var _rain: CPUParticles3D
var _autosave_timer := 0.0
var _weather_timer := 0.0
var _player: CharacterBody3D

func _ready() -> void:
    _create_environment()
    _create_world_geometry()
    _create_entities()
    _create_hud()
    _update_time_of_day()
    GameState.notify("Bem-vindo a Porto das Águas. Use WASD para explorar.", 5.0)

func _process(delta: float) -> void:
    if get_tree().paused:
        return
    GameState.world_hour += delta * 0.018
    if GameState.world_hour >= 24.0:
        GameState.world_hour -= 24.0
        GameState.world_day += 1
    _update_time_of_day()
    if is_instance_valid(_player) and is_instance_valid(_rain):
        _rain.global_position = _player.global_position + Vector3(0, 16, 0)
    _autosave_timer += delta
    if _autosave_timer >= 180.0:
        _autosave_timer = 0.0
        SaveSystem.save_game()
    _weather_timer += delta
    if _weather_timer >= 150.0:
        _weather_timer = 0.0
        _change_weather()

func _create_environment() -> void:
    var world_env := WorldEnvironment.new()
    _environment = Environment.new()
    _environment.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sky_material := ProceduralSkyMaterial.new()
    sky_material.sky_top_color = Color("244963")
    sky_material.sky_horizon_color = Color("d5a77c")
    sky_material.ground_bottom_color = Color("1a2528")
    sky_material.ground_horizon_color = Color("6b7770")
    sky.sky_material = sky_material
    _environment.sky = sky
    _environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
    _environment.ambient_light_energy = 0.65
    _environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    _environment.fog_enabled = true
    _environment.fog_light_color = Color("9bb3bb")
    _environment.fog_density = 0.0015
    world_env.environment = _environment
    add_child(world_env)

    _sun = DirectionalLight3D.new()
    _sun.name = "Sun"
    _sun.shadow_enabled = true
    _sun.directional_shadow_max_distance = 90.0
    _sun.light_energy = 1.2
    add_child(_sun)

    _rain = CPUParticles3D.new()
    _rain.name = "RainParticles"
    _rain.position = Vector3(0, 16, 0)
    _rain.amount = 260
    _rain.lifetime = 1.4
    _rain.emitting = false
    _rain.direction = Vector3(0, -1, 0)
    _rain.gravity = Vector3(0, -22, 0)
    _rain.initial_velocity_min = 14.0
    _rain.initial_velocity_max = 19.0
    _rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
    _rain.emission_box_extents = Vector3(45, 7, 45)
    var rain_mesh := SphereMesh.new()
    rain_mesh.radius = 0.018
    rain_mesh.height = 0.06
    var rain_material := StandardMaterial3D.new()
    rain_material.albedo_color = Color("91bfd8")
    rain_mesh.material = rain_material
    _rain.mesh = rain_mesh
    add_child(_rain)

func _update_time_of_day() -> void:
    var phase := GameState.world_hour / 24.0
    var sun_angle := (phase - 0.25) * TAU
    _sun.rotation = Vector3(deg_to_rad(-25.0), 0.0, 0.0)
    _sun.rotation.x = sun_angle
    var daylight := clampf(sin(phase * TAU - PI * 0.5) * 1.25 + 0.25, 0.08, 1.0)
    _sun.light_energy = daylight * (0.8 if GameState.weather_name == "Chuva" else 1.25)
    _sun.light_color = Color("ffd5a1").lerp(Color("d4e7ff"), clampf(daylight, 0.0, 1.0))
    _environment.ambient_light_energy = 0.18 + daylight * 0.55
    if GameState.weather_name == "Chuva":
        _environment.fog_density = 0.004
    else:
        _environment.fog_density = 0.0015

func _change_weather() -> void:
    GameState.weather_name = "Chuva" if GameState.weather_name == "Céu limpo" else "Céu limpo"
    _rain.emitting = GameState.weather_name == "Chuva"
    GameState.notify("O tempo mudou: %s." % GameState.weather_name)
    GameState.state_changed.emit()

func _create_world_geometry() -> void:
    _make_static_box("Ground", Vector3(0, -0.55, 0), Vector3(230, 1.0, 230), Color("52634c"))
    _make_flat_box("MainRoad", Vector3(0, 0.015, 0), Vector3(9.0, 0.04, 200), Color("30383b"))
    _make_flat_box("CrossRoad", Vector3(0, 0.018, 0), Vector3(190, 0.045, 8.0), Color("343c3f"))
    for z in range(-88, 90, 12):
        _make_flat_box("RoadLine", Vector3(0, 0.05, z), Vector3(0.16, 0.025, 5.0), Color("e1c77a"))
    for x in range(-82, 85, 16):
        _make_flat_box("CrossLine", Vector3(x, 0.052, 0), Vector3(6.0, 0.025, 0.13), Color("e1c77a"))

    # Canal/rio cenográfico a leste da cidade; o leito é delimitado por margem física.
    _make_flat_box("River", Vector3(73, 0.03, 0), Vector3(46, 0.08, 190), Color("285d70"))
    _make_static_box("RiverBank", Vector3(49, -0.2, 0), Vector3(2.0, 0.45, 190), Color("8a8068"))
    _make_static_box("Pier", Vector3(37, 0.25, 14), Vector3(22, 0.5, 5), Color("79583d"))

    # Quadras principais — silhuetas variadas, ainda sem arte final/interiores.
    var buildings := [
        [Vector3(-19,0,-22), Vector3(15,12,18), Color("b5a28a")],
        [Vector3(21,0,-25), Vector3(18,9,16), Color("9e8066")],
        [Vector3(-25,0,23), Vector3(16,8,17), Color("c3b69a")],
        [Vector3(22,0,25), Vector3(17,14,18), Color("8f9b99")],
        [Vector3(-45,0,-35), Vector3(22,11,16), Color("b5a38b")],
        [Vector3(46,0,-38), Vector3(20,10,19), Color("ab9274")],
        [Vector3(-48,0,36), Vector3(19,8,18), Color("9d927d")],
        [Vector3(45,0,43), Vector3(18,12,16), Color("b7a48d")],
        [Vector3(-76,0,-10), Vector3(20,7,22), Color("968b79")],
        [Vector3(-78,0,24), Vector3(17,9,18), Color("b7a48c")],
        [Vector3(11,0,62), Vector3(14,7,12), Color("c2ad8d")],
        [Vector3(-22,0,66), Vector3(17,8,15), Color("9d947f")],
    ]
    for index in range(buildings.size()):
        var item: Array = buildings[index]
        _make_building("Building_%02d" % index, item[0], item[1], item[2])

    # Praça, pontos de referência e vegetação periférica.
    _make_flat_box("CentralSquare", Vector3(0, 0.04, 15), Vector3(24, 0.08, 19), Color("a49a81"))
    _make_static_box("SquareMonument", Vector3(0, 0.9, 15), Vector3(1.5, 1.8, 1.5), Color("c7bda4"))
    _make_label_3d("PORTO DAS ÁGUAS", Vector3(0, 7, -4), 4.0)
    _make_label_3d("MIRANTE", Vector3(19, 4, -45), 2.4)
    for i in range(22):
        var angle := float(i) * TAU / 22.0
        var radius := 82.0 + float(i % 3) * 5.0
        _make_tree(Vector3(cos(angle) * radius, 0, sin(angle) * radius), 0.8 + float(i % 4) * 0.12)
    for i in range(8):
        _make_tree(Vector3(-12 + i * 3.4, 0, 26 + (i % 2) * 3), 0.85)

func _create_entities() -> void:
    _player = PLAYER_SCENE.instantiate()
    _player.position = Vector3(-3, 0.1, 25)
    add_child(_player)

    var mara = NPC_SCENE.instantiate()
    mara.name = "Mara"
    mara.set("npc_id", "mara")
    mara.set("display_name", "Mara")
    mara.position = Vector3(-3.0, 0.0, 15.0)
    add_child(mara)

    var vendor = VENDOR_SCENE.instantiate()
    vendor.name = "MercadoDoCais"
    vendor.position = Vector3(-8.0, 0.0, 17.0)
    add_child(vendor)

    var notes = COLLECTIBLE_SCENE.instantiate()
    notes.name = "FieldNotes"
    notes.position = Vector3(18.0, 0.8, -46.0)
    add_child(notes)

func _create_hud() -> void:
    var hud = HUD_SCENE.instantiate()
    add_child(hud)

func _make_static_box(object_name: String, position: Vector3, size: Vector3, color: Color) -> StaticBody3D:
    var body := StaticBody3D.new()
    body.name = object_name
    body.position = position
    var mesh_instance := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh_instance.mesh = mesh
    mesh_instance.material_override = _material(color)
    body.add_child(mesh_instance)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    collision.shape = shape
    body.add_child(collision)
    add_child(body)
    return body

func _make_flat_box(object_name: String, position: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
    var mesh_instance := MeshInstance3D.new()
    mesh_instance.name = object_name
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh_instance.mesh = mesh
    mesh_instance.position = position
    mesh_instance.material_override = _material(color)
    add_child(mesh_instance)
    return mesh_instance

func _make_building(object_name: String, position: Vector3, size: Vector3, color: Color) -> void:
    var body := StaticBody3D.new()
    body.name = object_name
    body.position = position
    var mesh_instance := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh_instance.mesh = mesh
    mesh_instance.position.y = size.y * 0.5
    mesh_instance.material_override = _material(color)
    body.add_child(mesh_instance)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    collision.shape = shape
    collision.position.y = size.y * 0.5
    body.add_child(collision)
    add_child(body)
    # Janelas repetidas em faixas: geometria leve, sem texturas externas nesta primeira versão.
    for floor_index in range(1, int(size.y / 3.0)):
        for side in [-1.0, 1.0]:
            var window := MeshInstance3D.new()
            var window_mesh := BoxMesh.new()
            window_mesh.size = Vector3(1.5, 1.0, 0.08)
            window.mesh = window_mesh
            window.position = Vector3(side * size.x * 0.25, floor_index * 2.7, -size.z * 0.5 - 0.05)
            window.material_override = _material(Color("526b72"))
            body.add_child(window)

func _make_tree(position: Vector3, scale_factor: float) -> void:
    var tree := StaticBody3D.new()
    tree.position = position
    var trunk := MeshInstance3D.new()
    var trunk_mesh := CylinderMesh.new()
    trunk_mesh.top_radius = 0.16 * scale_factor
    trunk_mesh.bottom_radius = 0.23 * scale_factor
    trunk_mesh.height = 2.2 * scale_factor
    trunk.mesh = trunk_mesh
    trunk.position.y = trunk_mesh.height * 0.5
    trunk.material_override = _material(Color("5c4735"))
    tree.add_child(trunk)
    var leaves := MeshInstance3D.new()
    var leaves_mesh := SphereMesh.new()
    leaves_mesh.radius = 1.05 * scale_factor
    leaves_mesh.height = 2.0 * scale_factor
    leaves.mesh = leaves_mesh
    leaves.position.y = 2.5 * scale_factor
    leaves.material_override = _material(Color("426b4b"))
    tree.add_child(leaves)
    var collision := CollisionShape3D.new()
    var shape := CylinderShape3D.new()
    shape.radius = 0.22 * scale_factor
    shape.height = 2.1 * scale_factor
    collision.shape = shape
    collision.position.y = 1.05 * scale_factor
    tree.add_child(collision)
    add_child(tree)

func _make_label_3d(text_value: String, position: Vector3, size: float) -> void:
    var label := Label3D.new()
    label.text = text_value
    label.position = position
    label.font_size = int(size * 12.0)
    label.outline_size = 8
    label.modulate = Color("f3e8ce")
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    add_child(label)

func _material(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.88
    return material
