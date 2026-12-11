extends Control
## กุญแจสีทอง หมุนเบาๆ ใช้ในหน้าแรกและหน้าจบ

var _t := 0.0


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	var s: float = min(size.x, size.y) / 200.0
	var c := size / 2.0
	draw_set_transform(c, sin(_t * 1.5) * 0.18 - 0.5, Vector2(s, s))
	var gold := Color("f2c14e")
	var dark := Color("b8862b")
	draw_circle(Vector2(-50, 0), 48, dark)
	draw_circle(Vector2(-50, 0), 40, gold)
	draw_circle(Vector2(-50, 0), 18, dark)
	draw_rect(Rect2(-12, -12, 120, 24), gold)
	draw_rect(Rect2(60, 12, 14, 26), gold)
	draw_rect(Rect2(86, 12, 14, 18), gold)
	draw_rect(Rect2(-12, -12, 120, 6), Color(1, 1, 1, 0.35))
	var sp := 0.5 + 0.5 * sin(_t * 4.0)
	draw_circle(Vector2(-72, -22), 6 * sp, Color(1, 1, 1, 0.9))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
