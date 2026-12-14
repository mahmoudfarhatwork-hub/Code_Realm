extends RefCounted
## Pure progression rules. XP thresholds are cumulative blocks of 100.

const MAX_LEVEL := 9999
const XP_PER_LEVEL := 100

static func level_for_xp(total_xp: int) -> int:
	var non_negative := maxi(total_xp, 0)
	return clampi(floori(float(non_negative) / float(XP_PER_LEVEL)) + 1, 1, MAX_LEVEL)

static func xp_into_level(total_xp: int) -> int:
	return maxi(total_xp, 0) % XP_PER_LEVEL

static func xp_to_next_level(total_xp: int) -> int:
	return XP_PER_LEVEL - xp_into_level(total_xp)

static func progress_ratio(total_xp: int) -> float:
	return float(xp_into_level(total_xp)) / float(XP_PER_LEVEL)
