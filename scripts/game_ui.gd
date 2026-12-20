extends CanvasLayer
class_name GameUI

signal start_requested
signal world_requested(world_id: int)
signal lesson_submitted(world_id: int, steps: Array[String])
signal lesson_closed
signal lesson_requested
signal mentor_challenge_requested
signal resume_requested
signal atlas_requested
signal menu_requested
signal settings_changed(key: String, value: Variant)
signal python_lab_requested
signal tutorial_completed_requested

var _root: Control
var _menu: Control
var _hud: Control
var _atlas: Control
var _lesson: Control
var _dialogue: Control
var _dialogue_title: Label
var _dialogue_body: Label
var _dialogue_objective: Label
var _settings: Control
var _pause: Control
var _settings_return_screen := "menu"
var _tutorial: Control
var _reward: Control
var _lesson_steps: Array[String] = []
var _lesson_output: Label
var _lesson_feedback: Label
var _hud_world: Label
var _hud_quest: Label
var _hud_level_progress: Label
var _hud_xp_bar: ProgressBar
var _hud_progress: Label
var _hud_health: Label
var _current_health := 3
var _maximum_health := 3
var _reward_details: Label
var _status: Label
var _tutorial_status: Label
var _atlas_grid: GridContainer
var _theme: Theme
var _tr: Dictionary
var _last_world_id := 0

func _ready() -> void:
	_build_theme()
	_tr = _load_translation(ProgressStore.language)
	_build_tree()
	_apply_accessibility()

func _build_theme() -> void:
	_theme = Theme.new()
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Noto Sans Arabic", "Segoe UI", "Arial"])
	_theme.default_font = font
	_theme.default_font_size = 20
	_theme.set_color("font_color", "Label", Color(0.91, 0.95, 1.0))
	_theme.set_color("font_color", "Button", Color(0.93, 0.97, 1.0))
	_theme.set_color("font_hover_color", "Button", Color(1, 1, 1))
	_theme.set_color("font_pressed_color", "Button", Color(1, 1, 1))
	_theme.set_color("font_disabled_color", "Button", Color(0.42, 0.48, 0.57))
	_theme.set_font_size("font_size", "Button", 19)
	_theme.set_font_size("font_size", "Label", 19)
	_theme.set_font_size("font_size", "ProgressBar", 18)

func _build_tree() -> void:
	_root = Control.new()
	_root.name = "UIRoot"
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.theme = _theme
	add_child(_root)
	var scrim := ColorRect.new()
	scrim.color = Color(0.015, 0.03, 0.055, 0.32)
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(scrim)
	_menu = _build_menu()
	_hud = _build_hud()
	_atlas = _build_atlas()
	_lesson = _build_lesson()
	_dialogue = _build_mentor_dialogue()
	_settings = _build_settings()
	_pause = _build_pause()
	_tutorial = _build_tutorial()
	_reward = _build_reward()
	_hide_all()
	_menu.show()

func _apply_accessibility() -> void:
	var is_arabic := ProgressStore.language == "ar"
	_root.layout_direction = Control.LAYOUT_DIRECTION_RTL if is_arabic else Control.LAYOUT_DIRECTION_LTR
	_theme.default_font_size = roundi(20.0 * ProgressStore.text_scale)
	for control in _root.find_children("*", "Control", true, false):
		control.layout_direction = _root.layout_direction
		if control.has_meta("base_font_size"):
			control.add_theme_font_size_override("font_size", roundi(float(control.get_meta("base_font_size")) * ProgressStore.text_scale))
	_theme.set_color("font_color", "Label", Color(0.91, 0.95, 1.0))
	_theme.set_color("font_color", "Button", Color(0.93, 0.97, 1.0))
	_theme.set_color("font_disabled_color", "Button", Color(0.42, 0.48, 0.57))
	if ProgressStore.high_contrast:
		_theme.set_color("font_color", "Label", Color.WHITE)
		_theme.set_color("font_color", "Button", Color.WHITE)
		_theme.set_color("font_disabled_color", "Button", Color(0.7, 0.74, 0.8))
	_tr = _load_translation(ProgressStore.language)

func _build_menu() -> Control:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)
	var panel := _panel()
	panel.custom_minimum_size = Vector2(640, 650)
	center.add_child(panel)
	var column := _column(panel, 18)
	var logo := TextureRect.new()
	logo.texture = load("res://assets/branding/code_realm_logo.svg")
	logo.custom_minimum_size = Vector2(104, 104)
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(logo)
	_label(column, _t("title", "مملكة الشيفرة"), 38, Color(0.4, 0.87, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
	_label(column, _t("subtitle", "رحلة ثلاثية الأبعاد لتعلّم البرمجة"), 22, Color(0.81, 0.9, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
	_add_spacer(column, 8)
	_button(column, _t("start", "ابدأ الرحلة"), func(): start_requested.emit())
	var menu_python_lab_button := _button(column, _t("python_lab", "مختبر Python"), func(): python_lab_requested.emit())
	menu_python_lab_button.name = "MenuPythonLabButton"
	_button(column, _t("atlas", "خريطة العوالم"), func():
		atlas_requested.emit()
		show_atlas()
	)
	_button(column, _t("settings", "الإعدادات"), func(): show_settings())
	_label(column, _t("controls", "WASD للحركة • Space للقفز • E للتفاعل"), 17, Color(0.69, 0.78, 0.9), HORIZONTAL_ALIGNMENT_CENTER)
	return center

func _build_hud() -> Control:
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_right", 22)
	margin.add_theme_constant_override("margin_bottom", 18)
	_root.add_child(margin)
	var overlay := Control.new()
	margin.add_child(overlay)
	var top := _panel()
	top.set_anchors_preset(Control.PRESET_TOP_LEFT)
	top.position = Vector2(0, 0)
	top.custom_minimum_size = Vector2(410, 205)
	overlay.add_child(top)
	var top_col := _column(top, 8)
	_hud_world = _label(top_col, "", 23, Color(0.4, 0.87, 1.0))
	_hud_quest = _label(top_col, "", 15, Color(0.98, 0.84, 0.43))
	_hud_quest.name = "HudStarterQuest"
	_hud_level_progress = _label(top_col, "", 16, Color(0.84, 0.9, 1.0))
	_hud_level_progress.name = "HudLevelProgress"
	_hud_xp_bar = ProgressBar.new()
	_hud_xp_bar.name = "HudXPBar"
	_hud_xp_bar.min_value = 0
	_hud_xp_bar.max_value = 100
	_hud_xp_bar.value = 0
	_hud_xp_bar.show_percentage = false
	_hud_xp_bar.custom_minimum_size = Vector2(0, 12)
	_hud_xp_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_col.add_child(_hud_xp_bar)
	_hud_progress = _label(top_col, "", 15, Color(0.84, 0.9, 1.0))
	_hud_health = _label(top_col, "", 15, Color(1.0, 0.62, 0.62))
	_hud_health.name = "HudHealth"
	set_health(_current_health, _maximum_health)
	var right := VBoxContainer.new()
	right.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	right.anchor_left = 1.0
	right.anchor_right = 1.0
	right.offset_left = -220
	right.offset_right = 0
	right.add_theme_constant_override("separation", 10)
	overlay.add_child(right)
	var hud_python_lab_button := _button(right, _t("python_lab", "مختبر Python"), func(): python_lab_requested.emit())
	hud_python_lab_button.name = "HudPythonLabButton"
	_button(right, _t("atlas_m", "خريطة العوالم [M]"), func():
		atlas_requested.emit()
		show_atlas()
	)
	_button(right, _t("open_challenge", "افتح التحدي"), func():
		lesson_requested.emit()
	)
	var bottom := _panel()
	bottom.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	bottom.anchor_top = 1.0
	bottom.anchor_bottom = 1.0
	bottom.offset_top = -76
	bottom.offset_bottom = 0
	bottom.custom_minimum_size = Vector2(440, 64)
	overlay.add_child(bottom)
	_status = _label(_column(bottom, 8), _t("controls_hint", "WASD • Space • E"), 17, Color(0.83, 0.9, 1.0))
	return margin

func _build_atlas() -> Control:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)
	var panel := _panel()
	panel.custom_minimum_size = Vector2(790, 650)
	center.add_child(panel)
	var column := _column(panel, 14)
	var head := _row(column, 12)
	_label(head, _t("world_atlas", "خريطة العوالم"), 29, Color(0.4, 0.87, 1.0))
	_button(head, _t("back", "رجوع"), func(): show_hud())
	_atlas_grid = GridContainer.new()
	_atlas_grid.columns = 2
	_atlas_grid.add_theme_constant_override("h_separation", 10)
	_atlas_grid.add_theme_constant_override("v_separation", 10)
	column.add_child(_atlas_grid)
	_refresh_atlas()
	return center

func _refresh_atlas() -> void:
	if _atlas_grid == null:
		return
	for child in _atlas_grid.get_children():
		child.queue_free()
	for item in GameCatalog.WORLDS:
		var id := int(item.id)
		var open := id <= ProgressStore.unlocked_world
		var complete := ProgressStore.completed_worlds.has(id)
		var name := String(item.name_ar if ProgressStore.language == "ar" else item.name)
		var state := _t("completed", "مكتمل") if complete else (_t("world_open", "متاح") if open else "🔒")
		var button := Button.new()
		button.custom_minimum_size = Vector2(340, 70)
		button.text = "%02d  %s    %s" % [id + 1, name, state]
		button.disabled = not open
		button.pressed.connect(func(): world_requested.emit(id))
		_atlas_grid.add_child(button)

func _build_lesson() -> Control:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)
	var panel := _panel()
	panel.custom_minimum_size = Vector2(760, 680)
	center.add_child(panel)
	var column := _column(panel, 12)
	var header := _row(column, 10)
	_label(header, _t("code_lab", "مختبر البرمجة"), 29, Color(0.4, 0.87, 1.0))
	_button(header, _t("close", "إغلاق"), _close_lesson)
	var lesson_title := _label(column, "", 22, Color(0.9, 0.94, 1.0))
	lesson_title.name = "LessonTitle"
	var lesson_intro := _label(column, "", 16, Color(0.74, 0.84, 0.96))
	lesson_intro.name = "LessonIntro"
	var code_panel := _panel()
	column.add_child(code_panel)
	var code_col := _column(code_panel, 7)
	_lesson_output = _label(code_col, _t("lesson_output_placeholder", "اختر تعليمة للبدء"), 18, Color(0.98, 0.84, 0.43))
	var pool_label := _label(column, _t("instruction_blocks", "كتل التعليمات"), 20, Color(0.88, 0.92, 1.0))
	pool_label.name = "TilePoolTitle"
	var pool := GridContainer.new()
	pool.name = "TilePool"
	pool.columns = 2
	pool.add_theme_constant_override("h_separation", 8)
	pool.add_theme_constant_override("v_separation", 8)
	column.add_child(pool)
	var actions := _row(column, 10)
	_button(actions, _t("undo", "تراجع خطوة"), func():
		if not _lesson_steps.is_empty():
			_lesson_steps.pop_back()
			_update_lesson_output()
	)
	_button(actions, _t("clear", "مسح"), func():
		_lesson_steps.clear()
		_update_lesson_output()
	)
	_button(actions, _t("run", "تشغيل"), func(): lesson_submitted.emit(_current_lesson_id, _lesson_steps.duplicate()))
	_lesson_feedback = _label(column, "", 17, Color(0.78, 0.88, 1.0))
	return center

func _build_mentor_dialogue() -> Control:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)
	var panel := _panel()
	panel.custom_minimum_size = Vector2(760, 470)
	center.add_child(panel)
	var column := _column(panel, 18)
	_dialogue_title = _label(column, "", 30, Color(0.4, 0.87, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
	_dialogue_title.name = "MentorDialogueTitle"
	_dialogue_body = _label(column, "", 21, Color(0.89, 0.93, 1.0))
	_dialogue_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dialogue_body.custom_minimum_size.y = 150
	_dialogue_objective = _label(column, "", 20, Color(0.98, 0.84, 0.43))
	_dialogue_objective.name = "MentorDialogueObjective"
	_dialogue_objective.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var actions := _row(column, 12)
	var start_button := _button(actions, _t("mentor_dialogue_start", "ابدأ التحدي"), func():
		mentor_challenge_requested.emit()
	)
	start_button.name = "MentorStartChallenge"
	var later_button := _button(actions, _t("mentor_dialogue_later", "لاحقاً"), func(): show_hud())
	later_button.name = "MentorDialogueLater"
	return center

var _current_lesson_id := 0

func show_lesson(world_id: int, feedback: String = "") -> void:
	_current_lesson_id = world_id
	_lesson_steps.clear()
	var definition := GameCatalog.world(world_id)
	var title := String(definition.name_ar if ProgressStore.language == "ar" else definition.name)
	var intro := String(definition.lesson_ar if ProgressStore.language == "ar" else definition.lesson)
	var title_label := _lesson.find_child("LessonTitle", true, false) as Label
	title_label.text = "%s — %s" % [title, String(definition.topic_ar if ProgressStore.language == "ar" else definition.topic)]
	title_label.add_theme_font_size_override("font_size", 22)
	var intro_label := _lesson.find_child("LessonIntro", true, false) as Label
	intro_label.text = intro
	_lesson_feedback.text = feedback
	var displayed_tiles: Array = definition.get("tiles_ar", definition.tiles) if ProgressStore.language == "ar" else definition.tiles
	_build_tiles(definition.tiles, displayed_tiles)
	_update_lesson_output()
	_show_only(_lesson)

func set_lesson_feedback(message: String, success: bool) -> void:
	_lesson_feedback.text = message
	_lesson_feedback.add_theme_color_override("font_color", Color(0.48, 1.0, 0.66) if success else Color(1.0, 0.77, 0.45))

func _build_tiles(tokens: Array, display_tokens: Array = []) -> void:
	var pool := _lesson.find_child("TilePool", true, false) as GridContainer
	for child in pool.get_children():
		child.queue_free()
	for index in tokens.size():
		var tile := String(tokens[index])
		var display_tile := String(display_tokens[index]) if index < display_tokens.size() else tile
		var button := Button.new()
		button.text = display_tile
		button.custom_minimum_size = Vector2(320, 54)
		button.pressed.connect(func():
			_lesson_steps.append(tile)
			_update_lesson_output()
		)
		pool.add_child(button)

func _update_lesson_output() -> void:
	var definition := GameCatalog.world(_current_lesson_id)
	var canonical_tiles: Array = definition.get("tiles", [])
	var localized_tiles: Array = definition.get("tiles_ar", canonical_tiles) if ProgressStore.language == "ar" else canonical_tiles
	var displayed_steps: Array[String] = []
	for step in _lesson_steps:
		var token_index := canonical_tiles.find(step)
		displayed_steps.append(String(localized_tiles[token_index]) if token_index >= 0 and token_index < localized_tiles.size() else step)
	_lesson_output.text = "\n".join(displayed_steps) if not displayed_steps.is_empty() else _t("lesson_output_placeholder", "ابدأ باختيار تعليمة")

func _build_settings() -> Control:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)
	var panel := _panel()
	panel.custom_minimum_size = Vector2(590, 510)
	center.add_child(panel)
	var column := _column(panel, 20)
	_label(column, _t("accessibility", "الإعدادات وإمكانية الوصول"), 28, Color(0.4, 0.87, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
	_button(column, _t("language", "اللغة: العربية"), func():
		var next_language := "en" if ProgressStore.language == "ar" else "ar"
		if ProgressStore.set_preference("language", next_language):
			_rebuild_for_language()
		else:
			set_status(_t("save_error", "تعذر حفظ الإعداد"))
	)
	var scale_row := _row(column, 8)
	_label(scale_row, _t("text_size", "حجم النص"), 18, Color(0.84, 0.9, 1.0))
	var slider := HSlider.new()
	slider.min_value = 0.85
	slider.max_value = 1.5
	slider.step = 0.05
	slider.value = ProgressStore.text_scale
	slider.value_changed.connect(func(value: float):
		settings_changed.emit("text_scale", value)
		_apply_accessibility()
	)
	scale_row.add_child(slider)
	_button(column, _t("contrast", "تباين مرتفع"), func():
		settings_changed.emit("high_contrast", not ProgressStore.high_contrast)
		_apply_accessibility()
	)
	_button(column, _t("sound", "الصوت: تشغيل / إيقاف"), func():
		settings_changed.emit("sound_enabled", not ProgressStore.sound_enabled)
	)
	var settings_back := _button(column, _t("back", "رجوع"), close_settings)
	settings_back.name = "SettingsBack"
	return center

func _build_pause() -> Control:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)
	var panel := _panel()
	panel.custom_minimum_size = Vector2(620, 430)
	center.add_child(panel)
	var column := _column(panel, 20)
	_label(column, _t("pause_title", "اللعبة متوقفة مؤقتاً"), 30, Color(0.4, 0.87, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
	var resume_button := _button(column, _t("pause_resume", "استئناف اللعب"), func(): resume_requested.emit())
	resume_button.name = "PauseResume"
	var settings_button := _button(column, _t("pause_settings", "الإعدادات"), func(): show_settings("pause"))
	settings_button.name = "PauseSettings"
	var menu_button := _button(column, _t("pause_menu", "العودة للقائمة الرئيسية"), func(): menu_requested.emit())
	menu_button.name = "PauseMainMenu"
	return center

func _build_tutorial() -> Control:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)
	var panel := _panel()
	panel.custom_minimum_size = Vector2(650, 400)
	center.add_child(panel)
	var column := _column(panel, 18)
	_label(column, _t("welcome", "أهلاً بك في مملكة الشيفرة!"), 30, Color(0.4, 0.87, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
	_label(column, _t("onboarding", "تحرك بـ WASD، اقفز بمفتاح Space، اقترب من بوابة واضغط E. افتح خريطة العوالم بـ M، ثم أكمل المختبر لفتح العالم التالي. اجمع البلورات لاكتساب عناصر ومكافآت."), 20, Color(0.86, 0.91, 1.0))
	_tutorial_status = _label(column, "", 16, Color(1.0, 0.72, 0.54))
	var continue_button := _button(column, _t("lets_go", "هيا نبدأ"), func():
		if ProgressStore.set_tutorial_seen(true):
			tutorial_completed_requested.emit()
		else:
			set_status(_t("save_error", "تعذر حفظ التقدم"))
	)
	continue_button.name = "TutorialContinue"
	return center

func _build_reward() -> Control:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)
	var panel := _panel()
	panel.custom_minimum_size = Vector2(540, 330)
	center.add_child(panel)
	var column := _column(panel, 18)
	_label(column, _t("great", "أحسنت!"), 32, Color(0.54, 1.0, 0.64), HORIZONTAL_ALIGNMENT_CENTER)
	_label(column, _t("reward", "أنهيت تحدي هذا العالم. تمت إضافة المكافآت إلى تقدمك."), 19, Color(0.87, 0.93, 1.0))
	_reward_details = _label(column, _t("reward_details", "+300 خبرة • +3 نجوم • +3 جواهر"), 20, Color(0.98, 0.84, 0.43), HORIZONTAL_ALIGNMENT_CENTER)
	_reward_details.name = "RewardDetails"
	_button(column, _t("continue", "تابع الاستكشاف"), func(): show_hud())
	return center

func show_menu() -> void:
	_hide_all()
	_menu.show()
	_apply_accessibility()

func show_hud() -> void:
	_hide_all()
	_hud.show()
	lesson_closed.emit()

func show_atlas() -> void:
	_refresh_atlas()
	_hide_all()
	_atlas.show()

func show_settings(return_screen: String = "menu") -> void:
	_settings_return_screen = return_screen if return_screen == "pause" else "menu"
	_hide_all()
	_settings.show()

func close_settings() -> void:
	if _settings_return_screen == "pause":
		show_pause()
	else:
		show_menu()

func translate_text(key: String, fallback: String = "") -> String:
	return _t(key, fallback)

func show_pause() -> void:
	_hide_all()
	_pause.show()
	_apply_accessibility()

func is_pause_visible() -> bool:
	return _pause != null and _pause.visible

func is_settings_visible() -> bool:
	return _settings != null and _settings.visible

func is_hud_visible() -> bool:
	return _hud != null and _hud.visible

func is_atlas_visible() -> bool:
	return _atlas != null and _atlas.visible

func is_lesson_visible() -> bool:
	return _lesson != null and _lesson.visible

func is_reward_visible() -> bool:
	return _reward != null and _reward.visible

func is_menu_visible() -> bool:
	return _menu != null and _menu.visible

func is_tutorial_visible() -> bool:
	return _tutorial != null and _tutorial.visible

func _close_lesson() -> void:
	show_hud()

func show_mentor_dialogue(world_id: int = 0) -> void:
	var definition := GameCatalog.world(world_id)
	if definition.is_empty():
		return
	var is_arabic := ProgressStore.language == "ar"
	var mentor_name := String(definition.get("mentor_ar" if is_arabic else "mentor_en", ""))
	var mission_title := String(definition.get("mission_title_ar" if is_arabic else "mission_title_en", ""))
	_dialogue_title.text = "%s • %s" % [mentor_name, mission_title]
	_dialogue_body.text = String(definition.get("dialogue_ar" if is_arabic else "dialogue_en", ""))
	_dialogue_objective.text = String(definition.get("objective_ar" if is_arabic else "objective_en", ""))
	if world_id == 0 and ProgressStore.starter_quest_stage == 1:
		_dialogue_body.text = _t("starter_quest_active_body", "أعد ترتيب التعليمات ثم أكمل التحدي لإحياء المنارة.")
		_dialogue_objective.text = _t("starter_quest_active_objective", "المهمة النشطة: أكمل تحدي منارة المنطق.")
	elif world_id == 0 and ProgressStore.starter_quest_stage >= 2:
		_dialogue_body.text = _t("starter_quest_complete_body", "لقد أحييت منارة المنطق وفتحت الطريق. أحسنت!")
		_dialogue_objective.text = _t("starter_quest_complete_objective", "اكتملت المهمة وحصلت على شارة منارة المنطق.")
	_show_only(_dialogue)
	_apply_accessibility()

func is_mentor_dialogue_visible() -> bool:
	return _dialogue != null and _dialogue.visible

func show_tutorial() -> void:
	_hide_all()
	_tutorial.show()

func show_reward() -> void:
	if _reward_details != null:
		_reward_details.text = _t("starter_quest_reward_details", "+400 خبرة • +3 نجوم • +3 جواهر • شارة المنارة") if ProgressStore.starter_quest_stage >= 2 else _t("reward_details", "+300 خبرة • +3 نجوم • +3 جواهر")
	_hide_all()
	_reward.show()

func refresh(world_id: int) -> void:
	_last_world_id = world_id
	if _hud_world == null:
		return
	var definition := GameCatalog.world(world_id)
	var name := String(definition.name_ar if ProgressStore.language == "ar" else definition.name)
	_hud_world.text = "%02d  %s" % [world_id + 1, name]
	match ProgressStore.starter_quest_stage:
		0:
			_hud_quest.text = _t("starter_quest_not_started", "المهمة: تحدث مع مرشد المنطق")
		1:
			_hud_quest.text = _t("starter_quest_active", "المهمة: أكمل تحدي منارة المنطق")
		_:
			_hud_quest.text = _t("starter_quest_complete", "المهمة مكتملة: منارة المنطق")
	var level_label := _t("level_short", "مستوى")
	var xp_label := _t("xp_short", "خبرة")
	_hud_level_progress.text = "%s %d   %s %d/%d" % [level_label, ProgressStore.level, xp_label, ProgressStore.xp_progress_in_level(), ProgressStore.xp_required_for_next_level()]
	_hud_xp_bar.max_value = ProgressStore.xp_required_for_next_level()
	_hud_xp_bar.value = ProgressStore.xp_progress_in_level()
	_hud_progress.text = "★ %d   ◆ %d   🎒 %d   🧪 %d/%d" % [ProgressStore.stars, ProgressStore.gems, ProgressStore.inventory.size(), ProgressStore.completed_python_lessons.size(), ProgressStore.python_lesson_total()]
	set_health(_current_health, _maximum_health)
	_refresh_atlas()
	_apply_accessibility()

func set_health(current: int, maximum: int) -> void:
	_current_health = maxi(0, current)
	_maximum_health = maxi(1, maximum)
	if _hud_health != null:
		var label := _t("health_short", "Health")
		_hud_health.text = "%s %d/%d" % [label, clampi(current, 0, maximum), maxi(1, maximum)]


func set_status(message: String) -> void:
	if _status != null:
		_status.text = message
	if _tutorial_status != null and _tutorial.visible:
		_tutorial_status.text = message

func _rebuild_for_language() -> void:
	var active_screen := "menu"
	var retained_lesson_steps := _lesson_steps.duplicate()
	var retained_lesson_feedback := _lesson_feedback.text if _lesson_feedback != null else ""
	var retained_settings_return_screen := _settings_return_screen
	if _settings != null and _settings.visible:
		active_screen = "settings"
	elif _lesson != null and _lesson.visible:
		active_screen = "lesson"
	elif _atlas != null and _atlas.visible:
		active_screen = "atlas"
	elif _dialogue != null and _dialogue.visible:
		active_screen = "dialogue"
	elif _pause != null and _pause.visible:
		active_screen = "pause"
	elif _tutorial != null and _tutorial.visible:
		active_screen = "tutorial"
	elif _reward != null and _reward.visible:
		active_screen = "reward"
	elif _hud != null and _hud.visible:
		active_screen = "hud"
	if is_instance_valid(_root):
		_root.queue_free()
	_tr = _load_translation(ProgressStore.language)
	_build_tree()
	_apply_accessibility()
	match active_screen:
		"settings": show_settings(retained_settings_return_screen)
		"pause": show_pause()
		"lesson":
			show_lesson(_current_lesson_id, retained_lesson_feedback)
			_lesson_steps = retained_lesson_steps
			_update_lesson_output()
		"atlas": show_atlas()
		"tutorial": show_tutorial()
		"dialogue": show_mentor_dialogue(_last_world_id)
		"reward": show_reward()
		"hud": show_hud()
		_: show_menu()
	refresh(_last_world_id)

func _hide_all() -> void:
	_menu.hide()
	_hud.hide()
	_atlas.hide()
	_lesson.hide()
	_dialogue.hide()
	_settings.hide()
	_pause.hide()
	_tutorial.hide()
	_reward.hide()

func _show_only(selected: Control) -> void:
	_hide_all()
	selected.show()

func _load_translation(language: String) -> Dictionary:
	var path := "res://localization/ui_%s.json" % language
	if FileAccess.file_exists(path):
		var value: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if value is Dictionary:
			return value
	return {}

func _t(key: String, fallback: String) -> String:
	return String(_tr.get(key, fallback))

func _panel() -> PanelContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.075, 0.13, 0.96)
	style.border_color = Color(0.24, 0.62, 0.86, 0.9)
	style.set_border_width_all(2)
	style.set_corner_radius_all(14)
	style.set_content_margin_all(20)
	panel.add_theme_stylebox_override("panel", style)
	return panel

func _column(parent: Control, separation: int) -> VBoxContainer:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", separation)
	parent.add_child(column)
	return column

func _row(parent: Control, separation: int) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", separation)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(row)
	return row

func _label(parent: Control, value: String, size: int, color: Color, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_RIGHT) -> Label:
	var label := Label.new()
	label.text = value
	label.horizontal_alignment = align
	label.add_theme_font_size_override("font_size", size)
	label.set_meta("base_font_size", size)
	label.add_theme_color_override("font_color", color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(label)
	return label

func _button(parent: Control, text_value: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = text_value
	button.custom_minimum_size = Vector2(210, 48)
	button.set_meta("base_font_size", 19)
	button.focus_mode = Control.FOCUS_ALL
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.11, 0.25, 0.4)
	style.border_color = Color(0.25, 0.62, 0.84)
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(8)
	button.add_theme_stylebox_override("normal", style)
	var hover := style.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.16, 0.39, 0.58)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	button.pressed.connect(callback)
	parent.add_child(button)
	return button

func _add_spacer(parent: Control, height: int) -> void:
	var spacer := Control.new()
	spacer.custom_minimum_size.y = height
	parent.add_child(spacer)
