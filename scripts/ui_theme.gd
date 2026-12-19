extends RefCounted
## Shared UI palette, multilingual fallback fonts, and accessible focus states.

static func palette(mode: String) -> Dictionary:
	if mode == "light":
		return {
			"background": Color("#edf3fb"), "surface": Color("#ffffff"), "surface_alt": Color("#e2ebf8"),
			"text": Color("#14243a"), "muted": Color("#52647e"), "accent": Color("#087eae"),
			"accent_hover": Color("#075d85"), "gold": Color("#a86b05"), "border": Color("#bfd0e5"),
			"danger": Color("#b43d56"), "success": Color("#19865a"), "on_accent": Color("#ffffff")
		}
	return {
		"background": Color("#081326"), "surface": Color("#101f37"), "surface_alt": Color("#1a2e4d"),
		"text": Color("#edf5ff"), "muted": Color("#a8bbd6"), "accent": Color("#16b9d5"),
		"accent_hover": Color("#32d4ed"), "gold": Color("#f5bd55"), "border": Color("#294568"),
		"danger": Color("#d65b72"), "success": Color("#49c995"), "on_accent": Color("#061326")
	}

static func make_theme(mode: String) -> Theme:
	var colors := palette(mode)
	var theme := Theme.new()
	var ui_font := SystemFont.new()
	ui_font.font_names = PackedStringArray(["Noto Sans Arabic", "Noto Sans", "Segoe UI", "Tahoma", "Arial", "DejaVu Sans"])
	theme.default_font = ui_font
	theme.default_font_size = 17

	var code_font := SystemFont.new()
	code_font.font_names = PackedStringArray(["Cascadia Code", "Consolas", "Courier New", "DejaVu Sans Mono"])
	theme.set_font("font", "TextEdit", code_font)
	theme.set_font_size("font_size", "TextEdit", 18)

	theme.set_color("font_color", "Label", colors["text"])
	theme.set_color("font_color", "Button", colors["text"])
	theme.set_color("font_hover_color", "Button", colors["on_accent"])
	theme.set_color("font_pressed_color", "Button", colors["on_accent"])
	theme.set_color("font_color", "LineEdit", colors["text"])
	theme.set_color("font_color", "TextEdit", colors["text"])
	theme.set_color("font_placeholder_color", "LineEdit", colors["muted"])
	theme.set_font_size("font_size", "Label", 17)
	theme.set_font_size("font_size", "Button", 17)
	theme.set_font_size("font_size", "LineEdit", 17)

	var panel := StyleBoxFlat.new()
	panel.bg_color = colors["surface"]
	panel.border_color = colors["border"]
	panel.set_border_width_all(1)
	panel.set_corner_radius_all(22)
	panel.content_margin_left = 24
	panel.content_margin_right = 24
	panel.content_margin_top = 20
	panel.content_margin_bottom = 20
	theme.set_stylebox("panel", "PanelContainer", panel)

	var normal := StyleBoxFlat.new()
	normal.bg_color = colors["surface_alt"]
	normal.border_color = colors["border"]
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(12)
	normal.content_margin_left = 18
	normal.content_margin_right = 18
	normal.content_margin_top = 11
	normal.content_margin_bottom = 11
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = colors["accent"]
	hover.border_color = colors["gold"]
	hover.set_border_width_all(2)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = colors["accent_hover"]
	pressed.border_color = colors["gold"]
	pressed.set_border_width_all(2)
	theme.set_stylebox("normal", "Button", normal)
	theme.set_stylebox("hover", "Button", hover)
	theme.set_stylebox("pressed", "Button", pressed)
	theme.set_stylebox("focus", "Button", hover)

	var input := StyleBoxFlat.new()
	input.bg_color = colors["background"]
	input.border_color = colors["border"]
	input.set_border_width_all(1)
	input.set_corner_radius_all(10)
	input.content_margin_left = 12
	input.content_margin_right = 12
	input.content_margin_top = 10
	input.content_margin_bottom = 10
	theme.set_stylebox("normal", "LineEdit", input)
	theme.set_stylebox("focus", "LineEdit", hover)
	theme.set_stylebox("normal", "TextEdit", input)
	theme.set_stylebox("focus", "TextEdit", input)
	return theme

static func apply(control: Control, mode: String) -> void:
	control.theme = make_theme(mode)
