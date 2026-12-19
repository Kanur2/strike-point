class_name Crosshair
extends Control
## Dynamic crosshair: spread-reactive lines + hitmarker ticks.

var target_spread := 6.0
var spread := 6.0
var hit_time := 0.0
var hit_color := UIStyle.GOOD

func _process(delta: float) -> void:
	spread = lerpf(spread, target_spread, min(1.0, delta * 11.0))
	hit_time = maxf(hit_time - delta, 0.0)
	queue_redraw()

func flash_hitmarker(headshot: bool) -> void:
	hit_time = 0.22
	hit_color = UIStyle.DANGER if headshot else Color(0.92, 0.92, 0.88)

func _draw() -> void:
	var c := size * 0.5
	var gap := spread * 0.65 + 5.0
	var length := 9.0
	var col := Color(0.86, 0.94, 0.84, 0.88)
	var w := 2.2
	draw_line(c + Vector2(gap, 0), c + Vector2(gap + length, 0), col, w)
	draw_line(c - Vector2(gap, 0), c - Vector2(gap + length, 0), col, w)
	draw_line(c + Vector2(0, gap), c + Vector2(0, gap + length), col, w)
	draw_line(c - Vector2(0, gap), c - Vector2(0, gap + length), col, w)
	draw_circle(c, 1.6, Color(col, 0.8))

	if hit_time > 0.0:
		var t := hit_time / 0.22
		var g := gap + 7.0
		var l := 7.0 * t + 4.0
		var hc := Color(hit_color, t)
		for dir in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
			draw_line(c + dir * g, c + dir * (g + l), hc, 2.6)
