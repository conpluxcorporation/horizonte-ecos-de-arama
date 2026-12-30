extends CanvasLayer

var _root: Control
var _status_label: Label
var _objective_label: Label
var _prompt_label: Label
var _notification_label: Label
var _inventory_panel: PanelContainer
var _journal_panel: PanelContainer
var _map_panel: PanelContainer
var _pause_panel: PanelContainer
var _toast_last := ""

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    add_to_group("hud")
    _build_interface()
    GameState.state_changed.connect(_refresh)
    MissionSystem.mission_changed.connect(_refresh)
    _refresh()

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("pause"):
        _toggle_pause()
        get_viewport().set_input_as_handled()
    elif event.is_action_pressed("toggle_inventory"):
        _toggle_panel(_inventory_panel)
        get_viewport().set_input_as_handled()
    elif event.is_action_pressed("toggle_journal"):
        _toggle_panel(_journal_panel)
        get_viewport().set_input_as_handled()
    elif event.is_action_pressed("toggle_map"):
        _toggle_panel(_map_panel)
        get_viewport().set_input_as_handled()

func _process(_delta: float) -> void:
    var hour := int(floor(GameState.world_hour))
    var minute := int(floor((GameState.world_hour - hour) * 60.0))
    _status_label.text = "DIA %02d  ·  %02d:%02d  ·  %s  ·  %d CR" % [GameState.world_day, hour, minute, GameState.weather_name.to_upper(), GameState.credits]
    _objective_label.text = "OBJETIVO  /  " + MissionSystem.objective_text()
    _notification_label.text = GameState.notification_text
    _notification_label.visible = not GameState.notification_text.is_empty()

func _build_interface() -> void:
    _root = Control.new()
    _root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(_root)

    var top_panel := _panel(Vector2(28, 24), Vector2(520, 86))
    _root.add_child(top_panel)
    var top_box := VBoxContainer.new()
    top_box.add_theme_constant_override("separation", 7)
    top_panel.add_child(top_box)
    _status_label = Label.new()
    _status_label.add_theme_font_size_override("font_size", 17)
    top_box.add_child(_status_label)
    _objective_label = Label.new()
    _objective_label.add_theme_font_size_override("font_size", 14)
    _objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    top_box.add_child(_objective_label)

    _prompt_label = Label.new()
    _prompt_label.text = "E  INTERAGIR"
    _prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _prompt_label.add_theme_font_size_override("font_size", 18)
    _prompt_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
    _prompt_label.position = Vector2(-100, -85)
    _prompt_label.size = Vector2(200, 40)
    _root.add_child(_prompt_label)

    _notification_label = Label.new()
    _notification_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _notification_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    _notification_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
    _notification_label.position = Vector2(-330, 125)
    _notification_label.size = Vector2(660, 54)
    _notification_label.add_theme_font_size_override("font_size", 17)
    _notification_label.add_theme_color_override("font_color", Color("fff0ce"))
    _notification_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    _root.add_child(_notification_label)

    _inventory_panel = _build_text_panel("INVENTÁRIO  ·  I", Vector2(28, 130), Vector2(320, 270))
    _journal_panel = _build_text_panel("DIÁRIO  ·  J", Vector2(28, 130), Vector2(370, 240))
    _map_panel = _build_text_panel("MAPA DA REGIÃO  ·  M", Vector2(28, 130), Vector2(430, 300))
    _root.add_child(_inventory_panel)
    _root.add_child(_journal_panel)
    _root.add_child(_map_panel)
    _inventory_panel.visible = false
    _journal_panel.visible = false
    _map_panel.visible = false
    _refresh_panels()

    var help := Label.new()
    help.text = "WASD mover  ·  Shift correr  ·  Espaço pular  ·  E interagir  ·  I inventário  ·  J diário  ·  M mapa  ·  Esc pausa"
    help.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
    help.position = Vector2(24, -34)
    help.size = Vector2(1100, 26)
    help.add_theme_font_size_override("font_size", 12)
    help.add_theme_color_override("font_color", Color(0.86, 0.89, 0.88, 0.85))
    _root.add_child(help)

    _pause_panel = _build_pause_panel()
    _root.add_child(_pause_panel)
    _pause_panel.visible = false

func _panel(position: Vector2, size: Vector2) -> PanelContainer:
    var panel := PanelContainer.new()
    panel.position = position
    panel.size = size
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.035, 0.055, 0.065, 0.88)
    style.border_color = Color(0.62, 0.72, 0.69, 0.45)
    style.set_border_width_all(1)
    style.set_corner_radius_all(12)
    style.content_margin_left = 16
    style.content_margin_right = 16
    style.content_margin_top = 12
    style.content_margin_bottom = 12
    panel.add_theme_stylebox_override("panel", style)
    return panel

func _build_text_panel(title_text: String, position: Vector2, size: Vector2) -> PanelContainer:
    var panel := _panel(position, size)
    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation", 10)
    panel.add_child(column)
    var title := Label.new()
    title.text = title_text
    title.add_theme_font_size_override("font_size", 16)
    title.add_theme_color_override("font_color", Color("d6bd8f"))
    column.add_child(title)
    var body := Label.new()
    body.name = "Body"
    body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    body.add_theme_font_size_override("font_size", 14)
    column.add_child(body)
    return panel

func _build_pause_panel() -> PanelContainer:
    var panel := _panel(Vector2(0, 0), Vector2(340, 310))
    panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    panel.position = Vector2(-170, -155)
    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation", 12)
    panel.add_child(column)
    var title := Label.new()
    title.text = "JOGO PAUSADO"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 22)
    column.add_child(title)
    var resume := _button("Continuar")
    resume.pressed.connect(_toggle_pause)
    column.add_child(resume)
    var save := _button("Salvar progresso")
    save.pressed.connect(func(): SaveSystem.save_game())
    column.add_child(save)
    var back := _button("Voltar ao menu")
    back.pressed.connect(_return_to_menu)
    column.add_child(back)
    return panel

func _button(text_value: String) -> Button:
    var button := Button.new()
    button.text = text_value
    button.custom_minimum_size = Vector2(0, 42)
    return button

func _toggle_pause() -> void:
    var will_pause := not get_tree().paused
    get_tree().paused = will_pause
    _pause_panel.visible = will_pause
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if will_pause else Input.MOUSE_MODE_CAPTURED

func _toggle_panel(panel: Control) -> void:
    panel.visible = not panel.visible
    if panel.visible:
        for other in [_inventory_panel, _journal_panel, _map_panel]:
            if other != panel:
                other.visible = false
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    else:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    _refresh_panels()

func _refresh() -> void:
    if is_instance_valid(_inventory_panel):
        _refresh_panels()

func _refresh_panels() -> void:
    if not is_instance_valid(_inventory_panel):
        return
    _set_panel_body(_inventory_panel, _inventory_text())
    _set_panel_body(_journal_panel, "MISSÃO ATUAL\n" + MissionSystem.objective_text() + "\n\nConcluídas: %d" % MissionSystem.completed_missions.size())
    _set_panel_body(_map_panel, "PORTO DAS ÁGUAS\n\nPraça Central — Mara e mercado\nMirante Antigo — caderno de campo\nCais do Rio — acesso à margem\n\nO mapa é um bloco regional inicial. Novas regiões serão adicionadas por streaming.")

func _set_panel_body(panel: PanelContainer, content: String) -> void:
    var body := panel.find_child("Body", true, false) as Label
    if body != null:
        body.text = content

func _inventory_text() -> String:
    if GameState.inventory.is_empty():
        return "Inventário vazio."
    var lines := PackedStringArray()
    for item_id in GameState.inventory.keys():
        var display := "Garrafa de água" if item_id == "water_bottle" else ("Caderno de campo" if item_id == "field_notes" else str(item_id))
        lines.append("• %s  × %d" % [display, int(GameState.inventory[item_id])])
    return "\n".join(lines) + "\n\nCréditos: %d" % GameState.credits

func _return_to_menu() -> void:
    get_tree().paused = false
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    get_tree().change_scene_to_file("res://scenes/menu.tscn")
