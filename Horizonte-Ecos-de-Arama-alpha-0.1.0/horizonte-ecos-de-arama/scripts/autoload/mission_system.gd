extends Node

signal mission_changed

# 0: ainda não falou com Mara; 1: procurar caderno; 2: voltar para Mara; 3: concluída.
var first_contact_stage: int = 0
var completed_missions: Array[String] = []

func reset_mission() -> void:
    first_contact_stage = 0
    completed_missions.clear()
    mission_changed.emit()

func talk_to_npc(npc_id: String) -> void:
    if npc_id != "mara":
        GameState.notify("A pessoa não tem nada a dizer agora.")
        return
    match first_contact_stage:
        0:
            first_contact_stage = 1
            GameState.notify("Mara: encontrei rastros perto do antigo mirante. Procure meu caderno de campo.")
        1:
            GameState.notify("Mara: o caderno deve estar perto do mirante, ao norte da praça.")
        2:
            if GameState.remove_item("field_notes", 1):
                first_contact_stage = 3
                completed_missions.append("primeiro_contato")
                GameState.add_credits(150)
                GameState.notify("Missão concluída! Mara pagou 150 créditos.")
            else:
                GameState.notify("Mara: você encontrou o caderno? Volte quando estiver com ele.")
        3:
            GameState.notify("Mara: obrigado por ajudar. Há muito mais para descobrir em Aramã.")
    mission_changed.emit()

func collect_item(item_id: String) -> void:
    if item_id == "field_notes" and first_contact_stage == 1:
        first_contact_stage = 2
        GameState.notify("Caderno de campo encontrado. Volte até Mara.")
        mission_changed.emit()

func objective_text() -> String:
    match first_contact_stage:
        0:
            return "Conheça Mara, perto da praça central."
        1:
            return "Encontre o caderno de campo no antigo mirante."
        2:
            return "Entregue o caderno para Mara."
        _:
            return "Explore Aramã e descubra novas histórias."

func save_data() -> Dictionary:
    return {"first_contact_stage": first_contact_stage, "completed_missions": completed_missions.duplicate()}

func load_data(data: Dictionary) -> void:
    first_contact_stage = clampi(int(data.get("first_contact_stage", 0)), 0, 3)
    completed_missions.clear()
    var saved := data.get("completed_missions", [])
    if saved is Array:
        for mission in saved:
            completed_missions.append(str(mission))
    mission_changed.emit()
