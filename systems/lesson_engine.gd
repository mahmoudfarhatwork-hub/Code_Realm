extends RefCounted
class_name LessonEngine
## Deterministic code-tile runner. Tokens are matched as instructions, never executed as script.

static func evaluate(world_id: int, submitted: Array[String]) -> Dictionary:
	var definition := GameCatalog.world(world_id)
	if definition.is_empty():
		return {"ok": false, "message": "Unknown learning world."}
	var expected: Array = definition["solution"]
	if submitted == expected:
		return {"ok": true, "message": String(definition["explain"]), "stars": 3}
	var correct_prefix := 0
	while correct_prefix < mini(submitted.size(), expected.size()) and submitted[correct_prefix] == expected[correct_prefix]:
		correct_prefix += 1
	if submitted.size() < expected.size():
		return {"ok": false, "message": "Your program has %d of %d steps. Add the next instruction." % [submitted.size(), expected.size()]}
	if correct_prefix >= expected.size():
		return {"ok": false, "message": "The program has extra instructions after the goal. Remove them and try again."}
	return {"ok": false, "message": "Step %d needs another instruction. Hint: %s" % [correct_prefix + 1, String(definition["topic"])]}
