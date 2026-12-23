extends RefCounted
class_name IdValidator
## Shared validation for stable, lowercase save/catalog identifiers.

static func is_valid_id(value: String) -> bool:
	if value.is_empty() or value.length() > 64:
		return false
	for character_index in range(value.length()):
		var character := value.substr(character_index, 1)
		var allowed := character >= "a" and character <= "z"
		allowed = allowed or (character >= "0" and character <= "9") or character == "_"
		if not allowed:
			return false
	return true
