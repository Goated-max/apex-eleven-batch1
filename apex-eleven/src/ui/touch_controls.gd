extends Control

signal released(id: int, held: float)

const OFFS: Array[Vector2] = [Vector2(-340, -110), Vector2(-220, -260), Vector2(-130, -110)]
const NAMES: Array[String] = ["PASS", "SHOOT", "SPRINT"]
const BR := 72.0

var joy := Vector2.ZERO
var fingers: Array[int] = [-1, -1, -1]
var times: Array[float] = [0.0, 0.0, 0.0]
var stick := -1
var origin := Vector2.ZERO
var knob := Vector2.ZERO

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func is_held(id: int) -> bool:
	return fingers[id] >= 0

func _center(i: int) -> Vector2:
	return size + OFFS[i]

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed:
			for i in 3:
				if fingers[i] < 0 and _center(i).distance_to(e.position) < BR * 1.2:
					fingers[i] = e.index
					times[i] = 0.0
					Input.vibrate_handheld(15)
					queue_redraw()
					return
			if stick < 0 and e.position.x < size.x * 0.5:
				stick = e.index
				origin = e.position
				knob = origin
		else:
			if e.index == stick:
				stick = -1
				joy = Vector2.ZERO
			for i in 3:
				if fingers[i] == e.index:
					fingers[i] = -1
					released.emit(i, times[i])
		queue_redraw()
	elif e is InputEventScreenDrag and e.index == stick:
		var d: Vector2 = (e.position - origin).limit_length(100.0)
		knob = origin + d
		joy = d / 100.0 if d.length() > 15.0 else Vector2.ZERO
		queue_redraw()

func _process(dt: float) -> void:
	for i in 3:
		if fingers[i] >= 0:
			times[i] += dt
			queue_redraw()

func _draw() -> void:
	for i in 3:
		var c := _center(i)
		draw_circle(c, BR, Color(1, 1, 1, 0.45 if fingers[i] >= 0 else 0.2))
		draw_string(ThemeDB.fallback_font, c + Vector2(-BR, 8), NAMES[i], HORIZONTAL_ALIGNMENT_CENTER, BR * 2, 24)
	if fingers[1] >= 0:
		draw_rect(Rect2(_center(1) + Vector2(-BR, -BR - 24), Vector2(BR * 2 * minf(times[1] / 0.9, 1.0), 12)), Color.ORANGE)
	if stick >= 0:
		draw_circle(origin, 100, Color(1, 1, 1, 0.12))
		draw_circle(knob, 45, Color(1, 1, 1, 0.4))
