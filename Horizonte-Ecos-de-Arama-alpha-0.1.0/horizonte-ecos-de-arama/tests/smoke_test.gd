extends SceneTree

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    assert(root.get_node_or_null("GameState") != null, "GameState autoload não encontrado")
    assert(root.get_node_or_null("MissionSystem") != null, "MissionSystem autoload não encontrado")
    assert(root.get_node_or_null("SaveSystem") != null, "SaveSystem autoload não encontrado")
    var menu := load("res://scenes/menu.tscn") as PackedScene
    var world := load("res://scenes/world.tscn") as PackedScene
    assert(menu != null, "Cena de menu não encontrada")
    assert(world != null, "Cena de mundo não encontrada")
    GameState.reset_new_game()
    MissionSystem.talk_to_npc("mara")
    assert(MissionSystem.first_contact_stage == 1, "Primeiro diálogo não avançou a missão")
    GameState.add_item("field_notes", 1)
    MissionSystem.collect_item("field_notes")
    assert(MissionSystem.first_contact_stage == 2, "Coleta não avançou a missão")
    print("SMOKE TEST PASSOU: autoloads, cenas e fluxo inicial de missão.")
    quit(0)
