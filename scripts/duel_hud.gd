extends Control

const TEXT_COLOR := Color(0.92, 0.90, 0.83, 0.92)
const MUTED_COLOR := Color(0.72, 0.79, 0.82, 0.75)
const GOLD_COLOR := Color(0.91, 0.70, 0.36, 0.92)

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	var s := size
	if s.x <= 0 or s.y <= 0:
		return
	var joystick_center := Vector2(s.x * 0.15, s.y * 0.79)
	var fight_center := Vector2(s.x * 0.83, s.y * 0.79)
	var font := ThemeDB.fallback_font
	var font_size := 15

	# Movement stick guide.
	draw_circle(joystick_center, 62.0, Color(0.12, 0.16, 0.19, 0.30))
	draw_arc(joystick_center, 62.0, 0, TAU, 64, MUTED_COLOR, 2.0, true)
	draw_circle(joystick_center, 22.0, Color(0.65, 0.75, 0.81, 0.20))
	draw_arc(joystick_center, 22.0, 0, TAU, 48, MUTED_COLOR, 1.5, true)
	draw_string(font, joystick_center + Vector2(-27, 88), "MOVE", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, TEXT_COLOR)

	# Fixed fighting cursor: the finger drags from this fixed anchor.
	draw_circle(fight_center, 54.0, Color(0.18, 0.13, 0.07, 0.25))
	draw_arc(fight_center, 54.0, 0, TAU, 72, GOLD_COLOR, 2.5, true)
	draw_arc(fight_center, 43.0, 0, TAU, 72, Color(0.91, 0.70, 0.36, 0.40), 1.0, true)
	draw_line(fight_center + Vector2(-68, 0), fight_center + Vector2(-42, 0), GOLD_COLOR, 1.5)
	draw_line(fight_center + Vector2(42, 0), fight_center + Vector2(68, 0), GOLD_COLOR, 1.5)
	draw_line(fight_center + Vector2(0, -68), fight_center + Vector2(0, -42), GOLD_COLOR, 1.5)
	draw_line(fight_center + Vector2(0, 42), fight_center + Vector2(0, 68), GOLD_COLOR, 1.5)
	draw_circle(fight_center, 4.0, GOLD_COLOR)
	draw_string(font, fight_center + Vector2(-31, 88), "FIGHT", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, GOLD_COLOR)

	# Small instruction for desktop testing.
	draw_string(font, Vector2(s.x * 0.5 - 170, s.y - 22), "LMB drag: attack  |  RMB drag: look  |  F: focus", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, MUTED_COLOR)
