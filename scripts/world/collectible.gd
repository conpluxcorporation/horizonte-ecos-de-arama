extends Area3D

@export var item_id: String = "field_notes"
@export var display_name: String = "Caderno de campo"
@export var amount: int = 1

func interact(_player: Node) -> void:
    GameState.add_item(item_id, amount)
    MissionSystem.collect_item(item_id)
    GameState.notify("Coletado: %s × %d" % [display_name, amount])
    queue_free()
