extends RefCounted
## Deterministic, restricted lesson checkers. Learner text is parsed; never executed.

const ERROR_TRANSLATIONS := {
	"نوع التدريب غير مدعوم.": "This exercise type is not supported.",
	"الكود أطول من الحد المسموح لهذا التدريب.": "The code is longer than this exercise allows.",
	"اكتب تعليمة print واحدة فقط في هذا الدرس.": "Write exactly one print statement for this lesson.",
	"الصيغة المطلوبة: print(\"النص\") أو print('النص').": "Use this form: print(\"text\") or print('text').",
	"اكتب سطرًا لتعريف متغير، ثم سطرًا لطباعة المتغير.": "Write one line to define a variable, then one line to print it.",
	"عرّف المتغير باستخدام علامة =.": "Define the variable using the = sign.",
	"اسم المتغير يجب أن يبدأ بحرف أو _ ولا يكون print.": "A variable name must start with a letter or _ and cannot be print.",
	"قيمة المتغير يجب أن تكون نصاً بين علامتي تنصيص.": "The variable value must be text inside quotation marks.",
	"اكتب تعليمة print واحدة تحتوي على عملية جمع واحدة.": "Write one print statement containing a single addition.",
	"استخدم الصيغة print(عدد + عدد).": "Use the form print(number + number).",
	"هذا التمرين يقبل عملية جمع واحدة فقط.": "This exercise accepts only one addition operation.",
	"استخدم عددين صحيحين موجبين من دون علامات أو كسور.": "Use two positive whole numbers without signs or decimals.",
	"ضع النص بين علامتي تنصيص.": "Put the text inside quotation marks.",
	"يجب أن يبدأ النص بعلامة تنصيص مفردة أو مزدوجة.": "The text must start with a single or double quotation mark.",
	"علامتا التنصيص غير متطابقتين.": "The opening and closing quotation marks do not match.",
	"علامة التنصيص داخل النص غير مهروبة.": "A quotation mark inside the text is not escaped.",
	"تسلسل الهروب غير مكتمل.": "The escape sequence is incomplete.",
	"هذا التدريب يدعم فقط \\n و\\t و\\\\ وعلامات التنصيص المهروبة.": "This exercise supports only \\n, \\t, \\\\, and escaped quotation marks."
}

static func evaluate(source_code: String, exercise_type: String, language: String = "ar") -> Dictionary:
	var result: Dictionary
	match exercise_type:
		"print_string":
			result = evaluate_single_print(source_code)
		"variable_print":
			result = evaluate_variable_print(source_code)
		"integer_addition":
			result = evaluate_integer_addition(source_code)
		_:
			result = _failure("نوع التدريب غير مدعوم.")
	if language == "en" and not bool(result.get("success", false)):
		var message := String(result.get("message", ""))
		result["message"] = String(ERROR_TRANSLATIONS.get(message, "Review the required syntax and try again."))
	return result

static func evaluate_single_print(source_code: String) -> Dictionary:
	if source_code.length() > 200:
		return _failure("الكود أطول من الحد المسموح لهذا التدريب.")
	var lines := _meaningful_lines(source_code)
	if lines.size() != 1:
		return _failure("اكتب تعليمة print واحدة فقط في هذا الدرس.")
	var statement := lines[0]
	if not statement.begins_with("print(") or not statement.ends_with(")"):
		return _failure("الصيغة المطلوبة: print(\"النص\") أو print('النص').")
	var argument := statement.substr(6, statement.length() - 7).strip_edges()
	return _parse_string_literal(argument)

static func evaluate_variable_print(source_code: String) -> Dictionary:
	if source_code.length() > 240:
		return _failure("الكود أطول من الحد المسموح لهذا التدريب.")
	var lines := _meaningful_lines(source_code)
	if lines.size() != 2:
		return _failure("اكتب سطرًا لتعريف متغير، ثم سطرًا لطباعة المتغير.")
	var assignment := lines[0]
	var equals_position := assignment.find("=")
	if equals_position <= 0:
		return _failure("عرّف المتغير باستخدام علامة =.")
	var variable_name := assignment.substr(0, equals_position).strip_edges()
	if not _is_identifier(variable_name) or variable_name == "print":
		return _failure("اسم المتغير يجب أن يبدأ بحرف أو _ ولا يكون print.")
	var literal := assignment.substr(equals_position + 1).strip_edges()
	var parsed_value := _parse_string_literal(literal)
	if not parsed_value.get("success", false):
		return _failure("قيمة المتغير يجب أن تكون نصاً بين علامتي تنصيص.")
	if lines[1] != "print(" + variable_name + ")":
		return _failure("اطبع المتغير نفسه باستخدام print(" + variable_name + ").")
	return parsed_value

static func evaluate_integer_addition(source_code: String) -> Dictionary:
	if source_code.length() > 120:
		return _failure("الكود أطول من الحد المسموح لهذا التدريب.")
	var lines := _meaningful_lines(source_code)
	if lines.size() != 1:
		return _failure("اكتب تعليمة print واحدة تحتوي على عملية جمع واحدة.")
	var statement := lines[0]
	if not statement.begins_with("print(") or not statement.ends_with(")"):
		return _failure("استخدم الصيغة print(عدد + عدد).")
	var expression := statement.substr(6, statement.length() - 7)
	var plus_position := expression.find("+")
	if plus_position <= 0 or expression.find("+", plus_position + 1) >= 0:
		return _failure("هذا التمرين يقبل عملية جمع واحدة فقط.")
	var left := expression.substr(0, plus_position).strip_edges()
	var right := expression.substr(plus_position + 1).strip_edges()
	if not _is_unsigned_integer(left) or not _is_unsigned_integer(right):
		return _failure("استخدم عددين صحيحين موجبين من دون علامات أو كسور.")
	var total := int(left) + int(right)
	return {"success": true, "output": str(total), "message": ""}

static func _meaningful_lines(source_code: String) -> Array[String]:
	var lines: Array[String] = []
	for raw_line: String in source_code.split("\n"):
		var line := raw_line.strip_edges()
		if line.is_empty() or line.begins_with("#"):
			continue
		lines.append(line)
	return lines

static func _parse_string_literal(literal: String) -> Dictionary:
	if literal.length() < 2:
		return _failure("ضع النص بين علامتي تنصيص.")
	var quote := literal.substr(0, 1)
	if quote != "\"" and quote != "'":
		return _failure("يجب أن يبدأ النص بعلامة تنصيص مفردة أو مزدوجة.")
	if literal.substr(literal.length() - 1, 1) != quote:
		return _failure("علامتا التنصيص غير متطابقتين.")
	var inner := literal.substr(1, literal.length() - 2)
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

static func _is_identifier(value: String) -> bool:
	if value.is_empty() or value.length() > 30:
		return false
	for index in range(value.length()):
		var character := value.substr(index, 1)
		var is_letter := (character >= "a" and character <= "z") or (character >= "A" and character <= "Z")
		if index == 0:
			if not is_letter and character != "_":
				return false
		elif not is_letter and character != "_" and not (character >= "0" and character <= "9"):
			return false
	return true

static func _is_unsigned_integer(value: String) -> bool:
	if value.is_empty() or value.length() > 9:
		return false
	for index in range(value.length()):
		var character := value.substr(index, 1)
		if character < "0" or character > "9":
			return false
	return true

static func _failure(message: String) -> Dictionary:
	return {"success": false, "output": "", "message": message}
