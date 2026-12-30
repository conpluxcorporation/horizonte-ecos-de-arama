extends StaticBody3D

@export var item_id: String = "water_bottle"
@export var item_name: String = "Garrafa de água"
@export var price: int = 15

func interact(_player: Node) -> void:
    if GameState.spend_credits(price):
        GameState.add_item(item_id, 1)
        GameState.notify("Compra realizada: %s (-%d créditos)." % [item_name, price])
    else:
        GameState.notify("Créditos insuficientes. A garrafa custa %d." % price)
