extends Control

var _settings_panel: PanelContainer
var _fullscreen_check: CheckBox
var _sensitivity_slider: HSlider
var _continue_button: Button

func _ready() -> void:
    _build_menu()
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _build_menu() -> void:
    var background := ColorRect.new()
    background.color = Color("111e23")
    background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(background)

    var accent := ColorRect.new()
    accent.color = Color(0.18, 0.36, 0.37, 0.55)
    accent.position = Vector2(0, 0)
    accent.size = Vector2(560, 900)
    add_child(accent)

    var center := CenterContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(center)
    var column := VBoxContainer.new()
    column.custom_minimum_size = Vector2(360, 0)
    column.add_theme_constant_override("separation", 13)
    center.add_child(column)

    var eyebrow := Label.new()
    eyebrow.text = "UM MUNDO ÀS MARGENS DO IMPROVÁVEL"
    eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    eyebrow.add_theme_font_size_override("font_size", 12)
    eyebrow.add_theme_color_override("font_color", Color("c8b68f"))
    column.add_child(eyebrow)

    var title := Label.new()
    title.text = "HORIZONTE"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 52)
    title.add_theme_color_override("font_color", Color("eee4d1"))
    column.add_child(title)

    var subtitle := Label.new()
    subtitle.text = "ECOS DE ARAMÃ"
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.add_theme_font_size_override("font_size", 18)
    subtitle.add_theme_color_override("font_color", Color("d5ad74"))
    column.add_child(subtitle)

    var spacer := Control.new()
    spacer.custom_minimum_size.y = 28
    column.add_child(spacer)

    var new_game := _make_button("Novo jogo")
    new_game.pressed.connect(_start_new_game)
    column.add_child(new_game)

    _continue_button = _make_button("Continuar")
    _continue_button.disabled = not SaveSystem.has_save()
    _continue_button.pressed.connect(_continue_game)
    column.add_child(_continue_button)

    var settings := _make_button("Configurações")
    settings.pressed.connect(_toggle_settings)
    column.add_child(settings)

    var exit_button := _make_button("Sair")
    exit_button.pressed.connect(func(): get_tree().quit())
    column.add_child(exit_button)

    var footer := Label.new()
    footer.text = "ALPHA 0.1.0  ·  PORTO DAS ÁGUAS"
    footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    footer.add_theme_font_size_override("font_size", 11)
    footer.add_theme_color_override("font_color", Color("91a5a1"))
    column.add_child(footer)

    _settings_panel = _build_settings_panel()
    _settings_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    _settings_panel.position = Vector2(210, -125)
    add_child(_settings_panel)
    _settings_panel.visible = false

func _make_button(text_value: String) -> Button:
    var button := Button.new()
    button.text = text_value
    button.custom_minimum_size = Vector2(360, 48)
    button.add_theme_font_size_override("font_size", 16)
    return button

func _build_settings_panel() -> PanelContainer:
    var panel := PanelContainer.new()
    panel.custom_minimum_size = Vector2(320, 250)
    var style := StyleBoxFlat.new()
    style.bg_color = Color("1b2b30")
    style.set_corner_radius_all(12)
    style.content_margin_left = 18
    style.content_margin_right = 18
    style.content_margin_top = 16
    style.content_margin_bottom = 16
    panel.add_theme_stylebox_override("panel", style)
    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation", 12)
    panel.add_child(column)
    var title := Label.new()
    title.text = "CONFIGURAÇÕES"
    title.add_theme_font_size_override("font_size", 18)
    column.add_child(title)
    _fullscreen_check = CheckBox.new()
    _fullscreen_check.text = "Tela cheia"
    _fullscreen_check.button_pressed = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
    column.add_child(_fullscreen_check)
    var sensitivity_label := Label.new()
    sensitivity_label.text = "Sensibilidade do mouse"
    column.add_child(sensitivity_label)
    _sensitivity_slider = HSlider.new()
    _sensitivity_slider.min_value = 0.0005
    _sensitivity_slider.max_value = 0.01
    _sensitivity_slider.step = 0.0001
    _sensitivity_slider.value = GameState.mouse_sensitivity
    column.add_child(_sensitivity_slider)
    var save := _make_button("Aplicar")
    save.custom_minimum_size.x = 0
    save.pressed.connect(_apply_settings)
    column.add_child(save)
    var close := _make_button("Fechar")
    close.custom_minimum_size.x = 0
    close.pressed.connect(func(): _settings_panel.visible = false)
    column.add_child(close)
    return panel

func _toggle_settings() -> void:
    _settings_panel.visible = not _settings_panel.visible

func _apply_settings() -> void:
    GameState.mouse_sensitivity = float(_sensitivity_slider.value)
    var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if _fullscreen_check.button_pressed else DisplayServer.WINDOW_MODE_WINDOWED
    DisplayServer.window_set_mode(mode)
    GameState.save_settings(_fullscreen_check.button_pressed)
    GameState.notify("Configurações aplicadas.")
    _settings_panel.visible = false

func _start_new_game() -> void:
    GameState.reset_new_game()
    get_tree().change_scene_to_file("res://scenes/world.tscn")

func _continue_game() -> void:
    if SaveSystem.load_game():
        get_tree().change_scene_to_file("res://scenes/world.tscn")
