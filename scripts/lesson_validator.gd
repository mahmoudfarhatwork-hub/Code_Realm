extends RefCounted
## A deliberately constrained checker for the V1 lesson. It never executes learner code.

static func evaluate_single_print(source_code: String) -> Dictionary:
	if source_code.length() > 200:
		return _failure("الكود أطول من الحد المسموح لهذا التدريب.")

	var meaningful_lines: Array[String] = []
	for raw_line: String in source_code.split("\n"):
		var line := raw_line.strip_edges()
		if line.is_empty() or line.begins_with("#"):
			continue
		meaningful_lines.append(line)

	if meaningful_lines.size() != 1:
		return _failure("اكتب تعليمة print واحدة فقط في هذا الدرس.")

	var statement := meaningful_lines[0]
	if not statement.begins_with("print(") or not statement.ends_with(")"):
		return _failure("الصيغة المطلوبة: print(\"النص\") أو print('النص').")

	var argument := statement.substr(6, statement.length() - 7).strip_edges()
	if argument.length() < 2:
		return _failure("ضع النص بين علامتي تنصيص داخل print().")

	var quote := argument.substr(0, 1)
	if quote != "\"" and quote != "'":
		return _failure("يجب أن يبدأ النص بعلامة تنصيص مفردة أو مزدوجة.")
	if argument.substr(argument.length() - 1, 1) != quote:
		return _failure("علامتا التنصيص غير متطابقتين.")

	var inner := argument.substr(1, argument.length() - 2)
	var output := ""
	var index := 0
	while index < inner.length():
		var character := inner.substr(index, 1)
		if character == quote:
			return _failure("علامة التنصيص داخل النص غير مهروبة.")
		if character == "\\":
			index += 1
			if index >= inner.length():
				return _failure("تسلسل الهروب غير مكتمل.")
			var escaped := inner.substr(index, 1)
			match escaped:
				"n":
					output += "\n"
				"t":
					output += "\t"
				"\\", "'", "\"":
					output += escaped
				_:
					return _failure("هذا التدريب يدعم فقط \\n و\\t و\\\\ وعلامات التنصيص المهروبة.")
		else:
			output += character
		index += 1

	return {"success": true, "output": output, "message": ""}

static func _failure(message: String) -> Dictionary:
	return {"success": false, "output": "", "message": message}
