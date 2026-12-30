extends Node

signal state_changed
signal notification_requested(message: String)

const SETTINGS_PATH := "user://settings.cfg"

var credits: int = 120
var inventory: Dictionary = {"water_bottle": 1}
var world_hour: float = 8.0
var world_day: int = 1
var weather_name: String = "Céu limpo"
var discovered_regions: Array[String] = ["Porto das Águas"]
var mouse_sensitivity: float = 0.0025
var notification_text: String = ""
var _notification_time: float = 0.0

func _ready() -> void:
    load_settings()

func _process(delta: float) -> void:
    if _notification_time > 0.0:
        _notification_time = maxf(0.0, _notification_time - delta)
        if _notification_time == 0.0:
            notification_text = ""
            state_changed.emit()

func reset_new_game() -> void:
    credits = 120
    inventory = {"water_bottle": 1}
    world_hour = 8.0
    world_day = 1
    weather_name = "Céu limpo"
    discovered_regions = ["Porto das Águas"]
    MissionSystem.reset_mission()
    notify("Uma nova jornada começa em Aramã.")
    state_changed.emit()

func add_item(item_id: String, amount: int = 1) -> void:
    if amount <= 0:
        return
    inventory[item_id] = int(inventory.get(item_id, 0)) + amount
    state_changed.emit()

func remove_item(item_id: String, amount: int = 1) -> bool:
    var current := int(inventory.get(item_id, 0))
    if amount <= 0 or current < amount:
        return false
    current -= amount
    if current == 0:
        inventory.erase(item_id)
    else:
        inventory[item_id] = current
    state_changed.emit()
    return true

func has_item(item_id: String, amount: int = 1) -> bool:
    return int(inventory.get(item_id, 0)) >= amount

func add_credits(amount: int) -> void:
    credits = maxi(0, credits + amount)
    state_changed.emit()

func spend_credits(amount: int) -> bool:
    if amount < 0 or credits < amount:
        return false
    credits -= amount
    state_changed.emit()
    return true

func notify(message: String, duration: float = 3.5) -> void:
    notification_text = message
    _notification_time = duration
    notification_requested.emit(message)
    state_changed.emit()

func save_data() -> Dictionary:
    return {
        "credits": credits,
        "inventory": inventory.duplicate(true),
        "world_hour": world_hour,
        "world_day": world_day,
        "weather_name": weather_name,
        "discovered_regions": discovered_regions.duplicate(),
    }

func load_data(data: Dictionary) -> void:
    credits = maxi(0, int(data.get("credits", 120)))
    var saved_inventory: Variant = data.get("inventory", {"water_bottle": 1})
    if saved_inventory is Dictionary:
        inventory = saved_inventory.duplicate(true)
    else:
        inventory = {"water_bottle": 1}
    world_hour = clampf(float(data.get("world_hour", 8.0)), 0.0, 24.0)
    world_day = maxi(1, int(data.get("world_day", 1)))
    weather_name = str(data.get("weather_name", "Céu limpo"))
    var regions = data.get("discovered_regions", ["Porto das Águas"])
    discovered_regions.clear()
    if regions is Array:
        for region in regions:
            discovered_regions.append(str(region))
    state_changed.emit()

func load_settings() -> void:
    var cfg := ConfigFile.new()
    if cfg.load(SETTINGS_PATH) == OK:
        mouse_sensitivity = clampf(float(cfg.get_value("controls", "mouse_sensitivity", 0.0025)), 0.0005, 0.01)
        var is_fullscreen := bool(cfg.get_value("display", "fullscreen", false))
        DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if is_fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)

func save_settings(fullscreen: bool = false) -> void:
    var cfg := ConfigFile.new()
    cfg.set_value("controls", "mouse_sensitivity", mouse_sensitivity)
    cfg.set_value("display", "fullscreen", fullscreen)
    cfg.save(SETTINGS_PATH)
