class_name HapticFeedback
extends Node

signal pulse(kind: String, duration_ms: int, amplitude: float)

const PATTERNS = {
	"blast": {"priority": 1, "duration": 48, "amplitude": 0.32, "gap": 0.30},
	"damage": {"priority": 2, "duration": 78, "amplitude": 0.62, "gap": 0.18},
	"nova": {"priority": 3, "duration": 120, "amplitude": 0.85, "gap": 0.42}
}
var enabled: bool = true
var suspended: bool = false
var pending: String = ""
var cooldown: float = 0.0

func request(kind: String) -> void:
	if not enabled or suspended or not PATTERNS.has(kind): return
	if pending.is_empty() or PATTERNS[kind].priority > PATTERNS[pending].priority:
		pending = kind

func suspend(value: bool) -> void:
	suspended = value
	if value: pending = ""

func _process(dt: float) -> void:
	cooldown = maxf(0, cooldown - dt)
	if not enabled or suspended:
		pending = ""; return
	if pending.is_empty() or cooldown > 0: return
	var kind = pending; pending = ""
	var pattern = PATTERNS[kind]
	cooldown = pattern.gap
	pulse.emit(kind, pattern.duration, pattern.amplitude)
	if OS.has_feature("mobile"):
		Input.vibrate_handheld(pattern.duration, pattern.amplitude)
