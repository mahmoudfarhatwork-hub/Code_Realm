extends Node
## Small, versioned save file for world unlocks, rewards, preferences, and inventory.

signal progress_changed

const SAVE_PATH := "user://code_realm_save.json"
const SAVE_VERSION := 1

var unlocked_world: int = 0
var current_world: int = 0
var completed_worlds: Array[int] = []
var stars: int = 0
var gems: int = 0
var inventory: Array[String] = []
var language: String = "ar"
var text_scale: float = 1.0
var high_contrast: bool = false
var sound_enabled: bool = true
var tutorial_seen: bool = false

func _ready() -> void:
	load_game()

func complete_world(world_id: int, reward_stars: int = 1) -> void:
	if world_id < 0 or world_id >= GameCatalog.WORLDS.size():
		return
	if not completed_worlds.has(world_id):
		completed_worlds.append(world_id)
		stars += maxi(1, reward_stars)
		gems += 3
		var collectible := "crystal_%02d" % world_id
		if not inventory.has(collectible):
			inventory.append(collectible)
		unlocked_world = mini(GameCatalog.WORLDS.size() - 1, maxi(unlocked_world, world_id + 1))
	save_game()
	progress_changed.emit()

func set_preference(key: String, value: Variant) -> void:
	match key:
		"language": language = "ar" if String(value) == "ar" else "en"
		"text_scale": text_scale = clampf(float(value), 0.85, 1.5)
		"high_contrast": high_contrast = bool(value)
		"sound_enabled": sound_enabled = bool(value)
	save_game()
	progress_changed.emit()

func set_current_world(world_id: int) -> void:
	if world_id < 0 or world_id > unlocked_world:
		return
	current_world = world_id
	save_game()

func to_save_data() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"current_world": current_world,
		"unlocked_world": unlocked_world,
		"completed_worlds": completed_worlds.duplicate(),
		"stars": stars,
		"gems": gems,
		"inventory": inventory.duplicate(),
		"language": language,
		"text_scale": text_scale,
		"high_contrast": high_contrast,
		"sound_enabled": sound_enabled,
		"tutorial_seen": tutorial_seen
	}

func save_game() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Could not open save file: " + error_string(FileAccess.get_open_error()))
		return
	file.store_string(JSON.stringify(to_save_data(), "\t"))

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not load_from_data(parsed):
		push_warning("Save file is unreadable or from an unsupported version; starting a new profile.")

func load_from_data(parsed: Variant) -> bool:
	if not parsed is Dictionary or int(parsed.get("version", 0)) != SAVE_VERSION:
		return false
	unlocked_world = clampi(int(parsed.get("unlocked_world", 0)), 0, GameCatalog.WORLDS.size() - 1)
	current_world = clampi(int(parsed.get("current_world", 0)), 0, unlocked_world)
	completed_worlds.clear()
	for item in parsed.get("completed_worlds", []):
		var id := int(item)
		if id >= 0 and id < GameCatalog.WORLDS.size() and not completed_worlds.has(id):
			completed_worlds.append(id)
	stars = maxi(0, int(parsed.get("stars", 0)))
	gems = maxi(0, int(parsed.get("gems", 0)))
	inventory.clear()
	for item in parsed.get("inventory", []):
		inventory.append(String(item))
	language = "ar" if String(parsed.get("language", "ar")) == "ar" else "en"
	text_scale = clampf(float(parsed.get("text_scale", 1.0)), 0.85, 1.5)
	high_contrast = bool(parsed.get("high_contrast", false))
	sound_enabled = bool(parsed.get("sound_enabled", true))
	tutorial_seen = bool(parsed.get("tutorial_seen", false))
	return true
