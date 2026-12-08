extends Node
## Combat event log (autoload "Log"). The HUD shows the newest lines briefly;
## the tests read it to check what happened.

signal added(text: String)

var lines: PackedStringArray = []


func add(text: String) -> void:
	lines.append(text)
	if lines.size() > 64:
		lines = lines.slice(lines.size() - 64)
	added.emit(text)


func clear() -> void:
	lines.clear()
