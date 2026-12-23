extends RefCounted
class_name LessonEngine
## Deterministic code-tile runner. Tokens are matched as instructions, never executed as script.

static func evaluate(world_id: int, submitted: Array[String], language: String = "en") -> Dictionary:
	var definition := GameCatalog.world(world_id)
	var is_arabic := language == "ar"
	if definition.is_empty():
		return {"ok": false, "message": "عالم التعلم غير معروف." if is_arabic else "Unknown learning world."}
	var expected: Array = definition["solution"]
	if submitted == expected:
		var explanation := String(definition.get("explain_ar", definition["explain"])) if is_arabic else String(definition["explain"])
		return {"ok": true, "message": explanation, "stars": 3}
	var correct_prefix := 0
	while correct_prefix < mini(submitted.size(), expected.size()) and submitted[correct_prefix] == expected[correct_prefix]:
		correct_prefix += 1
	if submitted.size() < expected.size():
		var missing_message := "برنامجك يحتوي على %d من %d خطوات. أضف التعليمة التالية." % [submitted.size(), expected.size()] if is_arabic else "Your program has %d of %d steps. Add the next instruction." % [submitted.size(), expected.size()]
		return {"ok": false, "message": missing_message}
	if correct_prefix >= expected.size():
		var extra_message := "أضفت تعليمات بعد الوصول إلى الهدف. احذف التعليمات الزائدة وحاول مرة أخرى." if is_arabic else "The program has extra instructions after the goal. Remove them and try again."
		return {"ok": false, "message": extra_message}
	var topic := String(definition.get("topic_ar", definition["topic"])) if is_arabic else String(definition["topic"])
	var step_message := "راجع الخطوة %d. تلميح: %s" % [correct_prefix + 1, topic] if is_arabic else "Step %d needs another instruction. Hint: %s" % [correct_prefix + 1, topic]
	return {"ok": false, "message": step_message}
