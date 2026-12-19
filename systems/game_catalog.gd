extends RefCounted
class_name GameCatalog

const WORLDS: Array[Dictionary] = [
	{"id": 0, "key": "foundations", "name": "Logic Meadows", "name_ar": "مروج المنطق", "mentor": "Logic Guide", "mentor_model": "01_foundations_logic.glb", "model": "01_foundations.glb", "topic": "Sequences and instructions", "topic_ar": "التسلسل والتعليمات", "lesson": "A computer follows instructions in order. Arrange the steps so the rover reaches the crystal.", "lesson_ar": "ينفذ الحاسوب التعليمات بالترتيب. رتب الخطوات كي تصل العربة إلى البلورة.", "solution": ["start", "move", "turn", "collect"], "tiles": ["start", "move", "turn", "collect", "repeat"], "explain": "Programs are ordered steps: start, act, adjust direction, then collect."},
	{"id": 1, "key": "languages", "name": "Language Lanterns", "name_ar": "فوانيس اللغات", "mentor": "Syntax Sage", "mentor_model": "02_programming_languages.glb", "model": "02_languages.glb", "topic": "Variables and values", "topic_ar": "المتغيرات والقيم", "lesson": "Store a number, use it to set the lantern color, then light the signal.", "lesson_ar": "خزن رقماً واستخدمه لاختيار لون الفانوس ثم أضئ الإشارة.", "solution": ["set gems = 3", "set color = blue", "if gems > 0", "light lantern"], "tiles": ["set gems = 3", "set color = blue", "if gems > 0", "light lantern", "set gems = 0"], "explain": "A variable gives a value a name. Later instructions can read that value."},
	{"id": 2, "key": "web", "name": "Web Kingdom", "name_ar": "مملكة الويب", "mentor": "Web Weaver", "mentor_model": "03_web_kingdom.glb", "model": "03_web_kingdom.glb", "topic": "Conditions", "topic_ar": "الشروط", "lesson": "Check whether the bridge is open before crossing it.", "lesson_ar": "تحقق من فتح الجسر قبل عبوره.", "solution": ["read bridge", "if open", "cross bridge", "else wait"], "tiles": ["read bridge", "if open", "cross bridge", "else wait", "cross bridge"], "explain": "A condition chooses a path based on whether a check is true or false."},
	{"id": 3, "key": "mobile", "name": "Mobile City", "name_ar": "مدينة الجوال", "mentor": "Pocket Pilot", "mentor_model": "04_mobile_city.glb", "model": "04_mobile_city.glb", "topic": "Loops", "topic_ar": "الحلقات", "lesson": "Repeat the same safe step three times to cross the glowing tiles.", "lesson_ar": "كرر الخطوة الآمنة ثلاث مرات لعبور البلاطات المضيئة.", "solution": ["repeat 3 times", "check tile", "step forward", "end repeat"], "tiles": ["repeat 3 times", "check tile", "step forward", "end repeat", "repeat forever"], "explain": "A loop runs a group of instructions repeatedly. A count keeps it bounded."},
	{"id": 4, "key": "desktop", "name": "Desktop Empire", "name_ar": "إمبراطورية الحاسوب", "mentor": "Desk Architect", "mentor_model": "05_desktop_empire.glb", "model": "05_desktop_empire.glb", "topic": "Functions", "topic_ar": "الدوال", "lesson": "Call a named helper that packs a supply crate, then deliver it.", "lesson_ar": "استدع دالة مساعدة لتجهيز صندوق الإمداد ثم أوصله.", "solution": ["define pack_crate", "add tools", "add battery", "return crate", "call pack_crate"], "tiles": ["define pack_crate", "add tools", "add battery", "return crate", "call pack_crate", "delete crate"], "explain": "A function packages reusable instructions under a name. Calling it runs those steps."},
	{"id": 5, "key": "automation", "name": "Automation Frontier", "name_ar": "حدود الأتمتة", "mentor": "Automation Ranger", "mentor_model": "06_automation_frontier.glb", "model": "06_automation.glb", "topic": "Debugging", "topic_ar": "تصحيح الأخطاء", "lesson": "Find and repair the one incorrect instruction in the sensor routine.", "lesson_ar": "اعثر على التعليمة الخاطئة في برنامج المستشعر وأصلحها.", "solution": ["read sensor", "if safe", "open gate", "else stop"], "tiles": ["read sensor", "if safe", "open gate", "else stop", "open gate", "if unsafe"], "explain": "Debugging means checking what a program does, finding the wrong step, and correcting it."},
	{"id": 6, "key": "gamecraft", "name": "Gamecraft Realms", "name_ar": "عوالم صناعة الألعاب", "mentor": "Game Smith", "mentor_model": "07_gamecraft_realms.glb", "model": "07_gamecraft.glb", "topic": "Events", "topic_ar": "الأحداث", "lesson": "Make the collectible react when the player touches it.", "lesson_ar": "اجعل العنصر القابل للجمع يستجيب عندما يلمسه اللاعب.", "solution": ["on touch", "play sparkle", "add score 1", "hide item"], "tiles": ["on touch", "play sparkle", "add score 1", "hide item", "on launch"], "explain": "Event-driven code waits for something to happen, then runs a response."},
	{"id": 7, "key": "data_ai", "name": "Data and AI Isles", "name_ar": "جزر البيانات والذكاء", "mentor": "Data Navigator", "mentor_model": "08_data_ai_lands.glb", "model": "08_data_ai.glb", "topic": "Data and algorithms", "topic_ar": "البيانات والخوارزميات", "lesson": "Sort the sample values from smallest to largest before choosing a route.", "lesson_ar": "رتب القيم من الأصغر إلى الأكبر قبل اختيار الطريق.", "solution": ["read values", "compare neighbors", "swap if needed", "repeat until sorted"], "tiles": ["read values", "compare neighbors", "swap if needed", "repeat until sorted", "pick randomly"], "explain": "An algorithm is a clear method. Comparing neighboring values repeatedly sorts this small list."},
	{"id": 8, "key": "systems", "name": "Systems Summit", "name_ar": "قمة الأنظمة", "mentor": "Systems Keeper", "mentor_model": "09_systems_infrastructure.glb", "model": "09_systems.glb", "topic": "Systems and state", "topic_ar": "الأنظمة والحالة", "lesson": "Check the power and network states before sending the message.", "lesson_ar": "تحقق من الطاقة والشبكة قبل إرسال الرسالة.", "solution": ["check power", "check network", "if both ready", "send message"], "tiles": ["check power", "check network", "if both ready", "send message", "send message first"], "explain": "Systems depend on parts and states. Check every required condition before an action."},
	{"id": 9, "key": "software", "name": "Software Citadel", "name_ar": "قلعة هندسة البرمجيات", "mentor": "Build Captain", "mentor_model": "10_software_engineering.glb", "model": "10_software_citadel.glb", "topic": "Plan, test, improve", "topic_ar": "التخطيط والاختبار والتحسين", "lesson": "Finish the capstone: plan the route, test each step, then deploy the fix.", "lesson_ar": "أنهِ المشروع: خطط للمسار، اختبر كل خطوة ثم انشر الإصلاح.", "solution": ["plan solution", "write steps", "run tests", "fix failures", "deploy safely"], "tiles": ["plan solution", "write steps", "run tests", "fix failures", "deploy safely", "skip tests"], "explain": "Software work is iterative: plan, build, test, repair, and release carefully."}
]

const WORLD_TRANSLATIONS: Array[Dictionary] = [
	{
		"tiles_ar": ["ابدأ", "تحرك", "انعطف", "اجمع البلورة", "كرر"],
		"explain_ar": "البرنامج عبارة عن خطوات مرتبة: ابدأ، ثم تحرك، وغيّر الاتجاه، وبعدها اجمع البلورة."
	},
	{
		"tiles_ar": ["اجعل gems = 3", "اجعل color = blue", "إذا كانت gems > 0", "أضئ الفانوس", "اجعل gems = 0"],
		"explain_ar": "المتغير يمنح القيمة اسماً. ويمكن للتعليمات اللاحقة قراءة هذه القيمة واستخدامها."
	},
	{
		"tiles_ar": ["اقرأ حالة الجسر", "إذا كان مفتوحاً", "اعبر الجسر", "وإلا انتظر", "اعبر الجسر"],
		"explain_ar": "يختار الشرط مسار التنفيذ بناءً على نتيجة الفحص: صحيحة أم خاطئة."
	},
	{
		"tiles_ar": ["كرر 3 مرات", "افحص البلاطة", "تقدم خطوة", "نهاية التكرار", "كرر بلا توقف"],
		"explain_ar": "تكرر الحلقة مجموعة من التعليمات. ويحدد العدد مرات التكرار حتى لا تستمر بلا نهاية."
	},
	{
		"tiles_ar": ["عرّف pack_crate", "أضف الأدوات", "أضف البطارية", "أعد الصندوق", "استدعِ pack_crate", "احذف الصندوق"],
		"explain_ar": "تجمع الدالة التعليمات القابلة لإعادة الاستخدام تحت اسم واحد. واستدعاؤها ينفذ تلك الخطوات."
	},
	{
		"tiles_ar": ["اقرأ المستشعر", "إذا كان آمناً", "افتح البوابة", "وإلا توقف", "افتح البوابة", "إذا كان غير آمن"],
		"explain_ar": "تصحيح الأخطاء يعني فحص سلوك البرنامج، واكتشاف التعليمة الخاطئة، ثم إصلاحها."
	},
	{
		"tiles_ar": ["عند اللمس", "شغّل الوميض", "أضف نقطة واحدة", "أخفِ العنصر", "عند بدء التشغيل"],
		"explain_ar": "ينتظر البرنامج المعتمد على الأحداث حدوث شيء معين، ثم ينفذ الاستجابة المناسبة."
	},
	{
		"tiles_ar": ["اقرأ القيم", "قارن العناصر المتجاورة", "بدّل عند الحاجة", "كرر حتى الترتيب", "اختر عشوائياً"],
		"explain_ar": "الخوارزمية طريقة واضحة لحل مشكلة. وتؤدي مقارنة العناصر المتجاورة وتبديلها إلى ترتيب هذه القائمة الصغيرة."
	},
	{
		"tiles_ar": ["افحص الطاقة", "افحص الشبكة", "إذا كان الاثنان جاهزين", "أرسل الرسالة", "أرسل الرسالة أولاً"],
		"explain_ar": "تعتمد الأنظمة على مكونات وحالات. افحص كل الشروط المطلوبة قبل تنفيذ الإجراء."
	},
	{
		"tiles_ar": ["خطط للحل", "اكتب الخطوات", "شغّل الاختبارات", "أصلح الإخفاقات", "انشر بأمان", "تجاوز الاختبارات"],
		"explain_ar": "تطوير البرمجيات عملية متكررة: خطط، وابنِ، واختبر، وأصلح، ثم أطلق الإصدار بعناية."
	}
]

static func world(index: int) -> Dictionary:
	if index < 0 or index >= WORLDS.size():
		return {}
	var definition: Dictionary = WORLDS[index].duplicate(true)
	definition.merge(WORLD_TRANSLATIONS[index], true)
	return definition

static func world_model_path(index: int) -> String:
	var item := world(index)
	return "res://assets/models/worlds/" + String(item.get("model", ""))

static func mentor_model_path(index: int) -> String:
	var item := world(index)
	return "res://assets/models/mentors/" + String(item.get("mentor_model", ""))
