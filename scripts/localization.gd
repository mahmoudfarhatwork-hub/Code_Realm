extends RefCounted
## Arabic-first and English UI copy, with recursive RTL/LTR text and alignment handling.

const TEXT := {
	"ar": {
		"title": "Code Realm", "tagline": "تعلّم البرمجة. ابنِ عالمك.", "start": "ابدأ المغامرة",
		"continue": "تابع رحلتك", "settings": "الإعدادات", "achievements": "الإنجازات", "quit": "خروج",
		"name": "اسم اللاعب", "language": "اللغة", "theme": "المظهر", "dark": "داكن", "light": "فاتح",
		"master_volume": "الصوت العام", "mouse_sensitivity": "حساسية حركة الكاميرا", "save": "حفظ", "back": "رجوع",
		"pause": "إيقاف مؤقت", "resume": "متابعة اللعب", "main_menu": "القائمة الرئيسية",
		"level": "المستوى", "xp": "الخبرة", "mentor": "المعلم", "talk": "اضغط E للتحدث مع المعلم",
		"lesson": "الدرس", "run": "تحقق من الإجابة", "hint": "تلميح", "close": "إغلاق",
		"success": "إجابة صحيحة!", "wrong": "حاول مرة أخرى", "completed": "أُنجز هذا الدرس من قبل.",
		"reward": "حصلت على %d نقطة خبرة.", "save_error": "تعذر حفظ التقدم؛ تحقق من مساحة التخزين.",
		"locked": "قريباً", "no_achievements": "أكمل الدروس لفتح إنجازاتك الأولى.",
		"progress": "التقدم", "lesson_name": "مرحباً بالعالم!", "lesson_content": "استخدم print() لعرض رسالة على الشاشة.",
		"lesson_hint": "اكتب print ثم ضع الرسالة بين علامتي تنصيص.",
		"lesson_note": "هذا تدريب محدود للتحقق من نص print؛ لا يتم تشغيل Python فعلياً في V1.",
		"output": "الناتج", "try_again": "عدّل الكود ثم تحقق مرة أخرى."
	},
	"en": {
		"title": "Code Realm", "tagline": "Learn to code. Build your world.", "start": "Start Adventure",
		"continue": "Continue Journey", "settings": "Settings", "achievements": "Achievements", "quit": "Quit",
		"name": "Player name", "language": "Language", "theme": "Appearance", "dark": "Dark", "light": "Light",
		"master_volume": "Master volume", "mouse_sensitivity": "Camera sensitivity", "save": "Save", "back": "Back",
		"pause": "Paused", "resume": "Resume game", "main_menu": "Main menu",
		"level": "Level", "xp": "XP", "mentor": "Mentor", "talk": "Press E to talk to the mentor",
		"lesson": "Lesson", "run": "Check answer", "hint": "Hint", "close": "Close",
		"success": "Correct answer!", "wrong": "Try again", "completed": "You have already completed this lesson.",
		"reward": "You earned %d XP.", "save_error": "Progress could not be saved; check available storage.",
		"locked": "Coming soon", "no_achievements": "Complete lessons to unlock your first achievements.",
		"progress": "Progress", "lesson_name": "Hello, World!", "lesson_content": "Use print() to display a message on the screen.",
		"lesson_hint": "Write print and put the message inside quotation marks.",
		"lesson_note": "This is a limited print-text checker; Python is not executed in V1.",
		"output": "Output", "try_again": "Edit your code and check again."
	}
}

static func text(key: String, language: String = "ar") -> String:
	var locale: String = "en" if language == "en" else "ar"
	return str(TEXT.get(locale, {}).get(key, TEXT["ar"].get(key, key)))

static func apply_direction(control: Control, language: String) -> void:
	var is_english := language == "en"
	control.layout_direction = Control.LAYOUT_DIRECTION_LTR if is_english else Control.LAYOUT_DIRECTION_RTL
	control.text_direction = Control.TEXT_DIRECTION_LTR if is_english else Control.TEXT_DIRECTION_RTL

	if control is CodeEdit:
		control.layout_direction = Control.LAYOUT_DIRECTION_LTR
		control.text_direction = Control.TEXT_DIRECTION_LTR
	elif control is Label:
		var label := control as Label
		if label.horizontal_alignment == HORIZONTAL_ALIGNMENT_LEFT or label.horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT:
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if is_english else HORIZONTAL_ALIGNMENT_RIGHT

	for child in control.get_children():
		if child is Control:
			apply_direction(child as Control, language)
