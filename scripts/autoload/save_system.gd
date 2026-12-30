extends Node

const SAVE_PATH := "user://save_slot_01.json"
const BACKUP_PATH := "user://save_slot_01.backup.json"
const TEMP_PATH := "user://save_slot_01.tmp"
const SAVE_VERSION := 1

func has_save() -> bool:
    return FileAccess.file_exists(SAVE_PATH) or FileAccess.file_exists(BACKUP_PATH)

func save_game() -> bool:
    var payload := {
        "version": SAVE_VERSION,
        "saved_at": Time.get_datetime_string_from_system(),
        "game_state": GameState.save_data(),
        "mission_state": MissionSystem.save_data(),
    }
    var file := FileAccess.open(TEMP_PATH, FileAccess.WRITE)
    if file == null:
        push_error("Não foi possível abrir o arquivo temporário de salvamento: %s" % error_string(FileAccess.get_open_error()))
        return false
    file.store_string(JSON.stringify(payload, "  "))
    file.close()

    var absolute_save := ProjectSettings.globalize_path(SAVE_PATH)
    var absolute_backup := ProjectSettings.globalize_path(BACKUP_PATH)
    var absolute_temp := ProjectSettings.globalize_path(TEMP_PATH)
    if FileAccess.file_exists(SAVE_PATH):
        if FileAccess.file_exists(BACKUP_PATH):
            DirAccess.remove_absolute(absolute_backup)
        var backup_error := DirAccess.rename_absolute(absolute_save, absolute_backup)
        if backup_error != OK:
            push_error("Falha ao criar backup do salvamento: %s" % error_string(backup_error))
            return false
    var replace_error := DirAccess.rename_absolute(absolute_temp, absolute_save)
    if replace_error != OK:
        push_error("Falha ao confirmar salvamento: %s" % error_string(replace_error))
        if FileAccess.file_exists(BACKUP_PATH):
            DirAccess.rename_absolute(absolute_backup, absolute_save)
        return false
    GameState.notify("Jogo salvo com segurança.")
    return true

func load_game() -> bool:
    var result := _read_payload(SAVE_PATH)
    if result.is_empty():
        push_warning("Save principal inválido ou ausente; tentando backup.")
        result = _read_payload(BACKUP_PATH)
    if result.is_empty():
        GameState.notify("Não foi encontrado um salvamento válido.")
        return false
    GameState.load_data(result.get("game_state", {}))
    MissionSystem.load_data(result.get("mission_state", {}))
    GameState.notify("Progresso carregado.")
    return true

func _read_payload(path: String) -> Dictionary:
    if not FileAccess.file_exists(path):
        return {}
    var file := FileAccess.open(path, FileAccess.READ)
    if file == null:
        push_error("Falha ao ler salvamento: %s" % error_string(FileAccess.get_open_error()))
        return {}
    var parsed: Variant = JSON.parse_string(file.get_as_text())
    file.close()
    if not parsed is Dictionary:
        return {}
    if int(parsed.get("version", -1)) != SAVE_VERSION:
        push_warning("Versão de salvamento não suportada.")
        return {}
    if typeof(parsed.get("game_state", {})) != TYPE_DICTIONARY or typeof(parsed.get("mission_state", {})) != TYPE_DICTIONARY:
        return {}
    return parsed
