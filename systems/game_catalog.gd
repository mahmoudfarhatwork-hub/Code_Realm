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

const NPC_MODEL_PATHS: Array[String] = [
	"res://assets/models/npcs/npc_01_guide.glb",
	"res://assets/models/npcs/npc_02_merchant.glb",
	"res://assets/models/npcs/npc_03_engineer.glb",
	"res://assets/models/npcs/npc_04_researcher.glb",
	"res://assets/models/npcs/npc_05_guard.glb",
	"res://assets/models/npcs/npc_06_explorer.glb",
	"res://assets/models/npcs/npc_07_archivist.glb",
	"res://assets/models/npcs/npc_08_mechanic.glb",
	"res://assets/models/npcs/npc_09_guide.glb",
	"res://assets/models/npcs/npc_10_merchant.glb",
	"res://assets/models/npcs/npc_11_engineer.glb",
	"res://assets/models/npcs/npc_12_researcher.glb",
	"res://assets/models/npcs/npc_13_guard.glb",
	"res://assets/models/npcs/npc_14_explorer.glb",
	"res://assets/models/npcs/npc_15_archivist.glb",
	"res://assets/models/npcs/npc_16_mechanic.glb",
	"res://assets/models/npcs/npc_17_guide.glb",
	"res://assets/models/npcs/npc_18_merchant.glb",
	"res://assets/models/npcs/npc_19_engineer.glb",
	"res://assets/models/npcs/npc_20_researcher.glb",
	"res://assets/models/npcs/npc_21_guard.glb",
	"res://assets/models/npcs/npc_22_explorer.glb",
	"res://assets/models/npcs/npc_23_archivist.glb",
	"res://assets/models/npcs/npc_24_mechanic.glb",
	"res://assets/models/npcs/npc_25_guide.glb",
	"res://assets/models/npcs/npc_26_merchant.glb",
	"res://assets/models/npcs/npc_27_engineer.glb",
	"res://assets/models/npcs/npc_28_researcher.glb",
	"res://assets/models/npcs/npc_29_guard.glb",
	"res://assets/models/npcs/npc_30_explorer.glb",
	"res://assets/models/npcs/npc_31_archivist.glb",
	"res://assets/models/npcs/npc_32_mechanic.glb",
	"res://assets/models/npcs/npc_33_guide.glb",
	"res://assets/models/npcs/npc_34_merchant.glb",
	"res://assets/models/npcs/npc_35_engineer.glb",
	"res://assets/models/npcs/npc_36_researcher.glb",
	"res://assets/models/npcs/npc_37_guard.glb",
	"res://assets/models/npcs/npc_38_explorer.glb",
	"res://assets/models/npcs/npc_39_archivist.glb",
	"res://assets/models/npcs/npc_40_mechanic.glb"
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

const WORLD_DIALOGUE: Array[Dictionary] = [
	{"mentor_ar":"مرشد المنطق","mentor_en":"Logic Guide","mission_title_ar":"المهمة 1: أعد تشغيل منارة المنطق","mission_title_en":"Mission 1: Restore the Logic Beacon","dialogue_ar":"أهلاً بك في مروج المنطق. توقفت العربة قبل البلورة لأن التعليمات لم تُرتب بعد. الحاسوب ينفذ الأوامر بالترتيب: ابدأ، ثم تحرك، ثم انعطف، وأخيراً اجمع البلورة. ساعدني في ترتيب الخطوات لإعادة تشغيل المنارة.","dialogue_en":"Welcome to Logic Meadows. The rover is stopped before the crystal because its instructions are out of order. A computer follows instructions in sequence: start, move, turn, and finally collect the crystal. Help me arrange the steps and restore the beacon.","objective_ar":"الهدف: رتّب التعليمات الأربع بالترتيب الصحيح للوصول إلى البلورة.","objective_en":"Objective: arrange the four instructions in order to reach the crystal."},
	{"mentor_ar":"حكيم الصياغة","mentor_en":"Syntax Sage","mission_title_ar":"المهمة 2: أضئ فوانيس اللغات","mission_title_en":"Mission 2: Light the Language Lanterns","dialogue_ar":"فوانيس المدينة لا تعرض لونها الصحيح. خزّن عدد الجواهر في متغير، واضبط قيمة اللون، ثم استخدم الشرط قبل إضاءة الإشارة. تذكّر أن المتغير اسم لقيمة يمكن للتعليمات قراءتها.","dialogue_en":"The city lanterns are showing the wrong color. Store the gem count in a variable, set the color value, then check the condition before lighting the signal. Remember: a variable names a value that later instructions can read.","objective_ar":"الهدف: اضبط المتغيرات، وتحقق من الشرط، ثم أضئ الفانوس.","objective_en":"Objective: set the variables, check the condition, then light the lantern."},
	{"mentor_ar":"ناسج الويب","mentor_en":"Web Weaver","mission_title_ar":"المهمة 3: اعبر جسر الويب","mission_title_en":"Mission 3: Cross the Web Bridge","dialogue_ar":"الجسر لا يسمح بالعبور في كل الحالات. اقرأ حالته أولاً؛ إن كان مفتوحاً فاعبر، وإلا فانتظر. هذا هو دور الشروط: اختيار المسار المناسب وفق نتيجة الفحص.","dialogue_en":"The bridge is not safe to cross in every state. Read its status first; cross only when it is open, otherwise wait. This is what conditions do: choose the correct path based on a check.","objective_ar":"الهدف: افحص حالة الجسر واختر المسار الآمن.","objective_en":"Objective: check the bridge state and choose the safe path."},
	{"mentor_ar":"رائد الجيب","mentor_en":"Pocket Pilot","mission_title_ar":"المهمة 4: اعبر البلاطات المضيئة","mission_title_en":"Mission 4: Cross the Glowing Tiles","dialogue_ar":"الممر طويل لكنه يتكرر بالنمط نفسه. بدلاً من كتابة الخطوة مراراً، استخدم حلقة محددة بثلاث مرات، وافحص البلاطة قبل التقدم. الحلقة تختصر التكرار وتبقى محدودة.","dialogue_en":"The path is long, but the same pattern repeats. Instead of writing the step again and again, use a loop that runs three times, checking each tile before moving. A counted loop repeats work while staying bounded.","objective_ar":"الهدف: كرر فحص البلاطة والتقدم ثلاث مرات فقط.","objective_en":"Objective: repeat the tile check and step exactly three times."},
	{"mentor_ar":"مهندس سطح المكتب","mentor_en":"Desk Architect","mission_title_ar":"المهمة 5: جهّز صندوق الإمداد","mission_title_en":"Mission 5: Pack the Supply Crate","dialogue_ar":"صندوق الإمداد يحتاج الأدوات والبطارية قبل تسليمه. اجمع خطوات التجهيز في دالة باسم واضح، ثم استدعِها. الدوال تساعدنا على إعادة استخدام مجموعة تعليمات بدلاً من تكرارها.","dialogue_en":"The supply crate needs tools and a battery before delivery. Group the packing steps inside a clearly named function, then call it. Functions let us reuse a set of instructions instead of repeating them.","objective_ar":"الهدف: عرّف دالة تجهيز الصندوق، ثم استدعها.","objective_en":"Objective: define the crate-packing function, then call it."},
	{"mentor_ar":"مستكشف الأتمتة","mentor_en":"Automation Ranger","mission_title_ar":"المهمة 6: أصلح روتين المستشعر","mission_title_en":"Mission 6: Repair the Sensor Routine","dialogue_ar":"روتين المستشعر يحتوي على تعليمة خاطئة قد تفتح البوابة في وقت غير آمن. افحص القراءة، وافتح البوابة فقط عندما تكون الحالة آمنة، وإلا فتوقف. ابحث عن الخطوة التي تكسر هذا المنطق.","dialogue_en":"The sensor routine contains a wrong instruction that could open the gate at an unsafe time. Read the sensor, open the gate only when the state is safe, and stop otherwise. Find the step that breaks this logic.","objective_ar":"الهدف: رتّب قراءة المستشعر والشرط وفرعي القرار بطريقة صحيحة.","objective_en":"Objective: arrange the sensor read, condition, and both decision branches correctly."},
	{"mentor_ar":"صانع الألعاب","mentor_en":"Game Smith","mission_title_ar":"المهمة 7: فعّل البلورة التفاعلية","mission_title_en":"Mission 7: Activate the Interactive Crystal","dialogue_ar":"البلورة يجب أن تستجيب عندما يلمسها اللاعب. اربط الحدث باستجابة واضحة: شغّل تأثير الوميض، أضف نقطة، ثم أخفِ العنصر حتى لا يُحتسب مرتين. هذه فكرة البرمجة المعتمدة على الأحداث.","dialogue_en":"The crystal should react when the player touches it. Connect the event to a clear response: play the sparkle, add one point, then hide the item so it cannot be collected twice. This is event-driven programming.","objective_ar":"الهدف: اربط حدث اللمس بالتأثير والنقطة وإخفاء العنصر.","objective_en":"Objective: connect the touch event to the effect, score, and item removal."},
	{"mentor_ar":"مستكشف البيانات","mentor_en":"Data Navigator","mission_title_ar":"المهمة 8: رتّب خريطة البيانات","mission_title_en":"Mission 8: Sort the Data Map","dialogue_ar":"القيم على الخريطة غير مرتبة. استخدم طريقة واضحة: اقرأ القيم، وقارن العناصر المتجاورة، وبدّل عند الحاجة، ثم كرر حتى تصبح القائمة مرتبة. هذه خطوات خوارزمية قابلة للتكرار.","dialogue_en":"The values on the map are out of order. Use a clear method: read the values, compare neighboring items, swap when needed, and repeat until the list is sorted. These are repeatable algorithmic steps.","objective_ar":"الهدف: رتّب خطوات المقارنة والتبديل حتى تكتمل القائمة.","objective_en":"Objective: order the comparison and swap steps until the list is sorted."},
	{"mentor_ar":"حارس الأنظمة","mentor_en":"Systems Keeper","mission_title_ar":"المهمة 9: أرسل رسالة النظام","mission_title_en":"Mission 9: Send the System Message","dialogue_ar":"لا ترسل الرسالة قبل التأكد من جاهزية النظام. افحص الطاقة والشبكة، ثم أرسل فقط عندما تكون الحالتان جاهزتين. ترتيب الفحوصات يحمي النظام من تنفيذ إجراء قبل توفر متطلباته.","dialogue_en":"Do not send the message before confirming the system is ready. Check power and network, then send only when both are ready. Ordering the checks prevents an action from running before its requirements are met.","objective_ar":"الهدف: افحص الطاقة والشبكة قبل إرسال الرسالة.","objective_en":"Objective: check power and network before sending the message."},
	{"mentor_ar":"قائد البناء","mentor_en":"Build Captain","mission_title_ar":"المهمة 10: جهّز الإصدار النهائي","mission_title_en":"Mission 10: Prepare the Final Build","dialogue_ar":"وصلنا إلى مشروع التخرج. خطط للحل، واكتب الخطوات، وشغّل الاختبارات. إن فشلت بعض الاختبارات فأصلح المشكلة قبل النشر. لا تتجاوز الاختبارات لمجرد الوصول إلى الإصدار بسرعة.","dialogue_en":"We have reached the capstone. Plan the solution, write the steps, and run the tests. If tests fail, fix the problem before deployment. Do not skip tests just to ship faster.","objective_ar":"الهدف: خطط، ونفّذ، واختبر، وأصلح، ثم انشر بأمان.","objective_en":"Objective: plan, build, test, fix, and deploy safely."}
]

static func world(index: int) -> Dictionary:
	if index < 0 or index >= WORLDS.size():
		return {}
	var definition: Dictionary = WORLDS[index].duplicate(true)
	definition.merge(WORLD_TRANSLATIONS[index], true)
	definition.merge(WORLD_DIALOGUE[index], true)
	return definition

static func world_model_path(index: int) -> String:
	var item := world(index)
	return "res://assets/models/worlds/" + String(item.get("model", ""))

static func mentor_model_path(index: int) -> String:
	var item := world(index)
	return "res://assets/models/mentors/" + String(item.get("mentor_model", ""))
