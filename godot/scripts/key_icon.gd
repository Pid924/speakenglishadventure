extends Control
## กุญแจสีทอง หมุนเบาๆ ใช้ในหน้าแรกและหน้าจบ

var _t := 0.0
var kind := "key"   # key = กุญแจ, lily = พระจันทร์เหนือทะเลสาบ, phone = โทรศัพท์ปริศนา


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	var s: float = min(size.x, size.y) / 200.0
	var c := size / 2.0
	if kind == "lily":
		_draw_lake(c, s)
		return
	if kind == "phone":
		_draw_phone(c, s)
		return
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


func _draw_phone(c: Vector2, s: float) -> void:
	draw_set_transform(c, 0.0, Vector2(s, s))
	draw_circle(Vector2.ZERO, 92, Color("1f5f63"))
	# คลื่นเสียงกริ่ง
	var ring := fmod(_t, 1.6)
	for i in 3:
		var a: float = clamp(1.0 - absf(ring - i * 0.3) * 1.6, 0.15, 1.0)
		for sx in [0.0, PI]:
			draw_arc(Vector2(0, -34), 58 + i * 10, sx - 0.42, sx + 0.42, 12, Color(1, 0.88, 0.5, a), 5.0, true)
	# ตัวเครื่องสีแดงแบบหมุน
	var red := Color("d8433b")
	draw_colored_polygon(PackedVector2Array([Vector2(-32, -18), Vector2(32, -18), Vector2(56, 50), Vector2(-56, 50)]), red)
	draw_rect(Rect2(-58, 46, 116, 12), red.darkened(0.25))
	draw_circle(Vector2(0, 18), 25, Color("fff6e4"))
	for i in 9:
		var g := i * 0.6 - 0.6
		draw_circle(Vector2(cos(g), sin(g)) * 17 + Vector2(0, 18), 3.4, red.darkened(0.3))
	draw_circle(Vector2(0, 18), 7, red)
	# หูฟังสั่นตอนกริ่งดัง
	var sh := sin(_t * 38.0) * 0.05 if ring < 0.9 else 0.0
	draw_set_transform(c + Vector2(0, -34) * s, sh, Vector2(s, s))
	draw_rect(Rect2(-42, -13, 84, 15), red.lightened(0.08))
	for sx in [-1.0, 1.0]:
		draw_circle(Vector2(45 * sx, 2), 15, red.lightened(0.08))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_lake(c: Vector2, s: float) -> void:
	draw_set_transform(c, 0.0, Vector2(s, s))
	draw_circle(Vector2(0, 0), 92, Color("1f3057"))
	# พระจันทร์เสี้ยว
	var glow := 0.5 + 0.5 * sin(_t * 1.6)
	draw_circle(Vector2(-18, -32), 40 + glow * 4, Color(1, 0.95, 0.7, 0.15))
	draw_circle(Vector2(-18, -32), 32, Color("f8e7a6"))
	draw_circle(Vector2(-4, -40), 28, Color("1f3057"))
	# ต้นสน
	for x in [-62.0, 52.0, 70.0]:
		draw_colored_polygon(PackedVector2Array([Vector2(x, -28), Vector2(x - 16, 20), Vector2(x + 16, 20)]), Color("16233f"))
	# ทะเลสาบ + ระลอกคลื่น
	draw_rect(Rect2(-80, 20, 160, 40), Color("2d4a7c"))
	for i in 3:
		var y := 30.0 + i * 10.0
		var o := sin(_t * 2.0 + i) * 6.0
		draw_line(Vector2(-40 + o, y), Vector2(20 + o, y), Color(1, 0.95, 0.75, 0.55 - i * 0.12), 3.0)
	# โรงเก็บเรือ
	draw_colored_polygon(PackedVector2Array([Vector2(20, 18), Vector2(42, 0), Vector2(64, 18)]), Color("6b4a2f"))
	draw_rect(Rect2(24, 18, 36, 18), Color("8b5e3c"))
	draw_rect(Rect2(38, 22, 8, 8), Color(1, 0.85, 0.4, 0.6 + 0.4 * glow))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
