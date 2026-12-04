class_name GameCalendar
extends RefCounted
## Historical calendar. The game plays in daily cycles; at each midnight
## history jumps forward by a fixed number of months chosen at game start.

const EARLIEST_YEAR := 1919
const PERIOD_CHOICES := [1, 3, 6, 12, 24, 48]  # months per game day
const MONTH_NAMES := ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]

var months_per_day: int = 1
var month_index: int = EARLIEST_YEAR * 12  # months since January of year 0


func setup(start_year: int, p_months_per_day: int) -> void:
	month_index = maxi(start_year, EARLIEST_YEAR) * 12
	months_per_day = p_months_per_day if PERIOD_CHOICES.has(p_months_per_day) else 1


func year() -> int:
	return month_index / 12


func month() -> int:
	return month_index % 12 + 1


func advance() -> void:
	month_index += months_per_day


func date_text() -> String:
	return "%s %d" % [MONTH_NAMES[month() - 1], year()]


static func period_text(months: int) -> String:
	if months == 1:
		return "1 month"
	if months < 12:
		return "%d months" % months
	if months == 12:
		return "1 year"
	return "%d years" % (months / 12)


func to_dict() -> Dictionary:
	return {"months_per_day": months_per_day, "month_index": month_index}


func load_dict(d: Dictionary) -> void:
	months_per_day = int(d.get("months_per_day", 1))
	if not PERIOD_CHOICES.has(months_per_day):
		months_per_day = 1
	month_index = maxi(int(d.get("month_index", EARLIEST_YEAR * 12)), EARLIEST_YEAR * 12)
