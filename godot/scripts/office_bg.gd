extends Control
## ฉากออฟฟิศวาดด้วยโค้ด แต่ละตัวละครมีมุมของตัวเอง
## front = true วาดเฉพาะโต๊ะ/เคาน์เตอร์ด้านหน้าตัวละคร
## focus = ตำแหน่งแนวนอน (0..1) ที่ตัวละครยืน ใช้วางเคาน์เตอร์

var place := "lina"
var front := false
var focus := Rect2(0, 0, 1, 1)
var _t := 0.0

const WALL := {
	"lina": [Color("dfe7f1"), Color("b9c7da")],
	"steve": [Color("efe2cc"), Color("cdb894")],
	"cherry": [Color("e7f2ea"), Color("b7d3c0")],
	"jack": [Color("f1e3e0"), Color("d2b5ae")],
}


func set_place(p: String) -> void:
	place = p
	queue_redraw()


func _process(delta: float) -> void:
	_t += delta
	if not front:
		queue_redraw()


func _grad(r: Rect2, top: Color, bottom: Color) -> void:
	draw_polygon(PackedVector2Array([r.position, r.position + Vector2(r.size.x, 0), r.end, r.position + Vector2(0, r.size.y)]),
		PackedColorArray([top, top, bottom, bottom]))


func _box(r: Rect2, c: Color, radius := 0.0) -> void:
	if radius <= 0.0:
		draw_rect(r, c)
		return
	var sb := StyleBoxFlat.new()
	sb.bg_color = c
	sb.set_corner_radius_all(int(radius))
	draw_style_box(sb, r)


func _draw() -> void:
	var w := size.x
	var full_h := size.y
	var floor_y: float = min(full_h * 0.80, focus.end.y)
	var h := floor_y / 0.80   # ความสูงของ "ห้อง" ใช้วางของประกอบฉาก
	var u: float = min(w, h) / 720.0
	if front:
		_draw_front(w, full_h, u)
		return
	var wc: Array = WALL[place]
	_grad(Rect2(0, 0, w, floor_y), wc[0], wc[1])
	# พื้น
	_grad(Rect2(0, floor_y, w, full_h - floor_y), Color("8a6f57"), Color("5e4a3a"))
	for i in int(w / (90 * u)) + 2:
		draw_line(Vector2(i * 90 * u, floor_y), Vector2(i * 90 * u - 60 * u, full_h), Color(0, 0, 0, 0.08), 2)
	draw_rect(Rect2(0, floor_y - 10 * u, w, 10 * u), Color(1, 1, 1, 0.35))

	# หน้าต่างพร้อมวิวเมือง
	var win_w := w * 0.30
	var win := Rect2(w * 0.60, h * 0.10, win_w, h * 0.42)
	if place == "jack":
		win.position.x = w * 0.08
	_box(win.grow(8 * u), Color("ffffff"), 6 * u)
	_grad(win, Color("8ec5f2"), Color("f6d7b0"))
	var seed_x := 0.0
	var bx := win.position.x
	var i2 := 0
	while bx < win.end.x:
		var bw := (26.0 + fmod(seed_x * 37.0, 30.0)) * u
		var bh := win.size.y * (0.25 + fmod(seed_x * 0.137, 0.45))
		var br := Rect2(bx, win.end.y - bh, min(bw, win.end.x - bx), bh)
		draw_rect(br, Color("6d7f99").lerp(Color("4b5b75"), fmod(seed_x * 0.31, 1.0)))
		for wy in range(int(br.size.y / (14 * u))):
			if (wy + i2) % 3 != 0:
				draw_rect(Rect2(br.position.x + 4 * u, br.position.y + 6 * u + wy * 14 * u, max(0.0, br.size.x - 8 * u), 4 * u), Color(1, 0.95, 0.7, 0.35))
		bx += bw + 3 * u
		seed_x += 1.7
		i2 += 1
	draw_line(Vector2(win.position.x + win.size.x / 2, win.position.y), Vector2(win.position.x + win.size.x / 2, win.end.y), Color.WHITE, 6 * u)
	draw_line(Vector2(win.position.x, win.position.y + win.size.y / 2), Vector2(win.end.x, win.position.y + win.size.y / 2), Color.WHITE, 6 * u)
	# แสงจากหน้าต่าง
	var glow := Color(1, 0.97, 0.85, 0.10 + 0.03 * sin(_t * 0.7))
	draw_polygon(PackedVector2Array([win.position + Vector2(0, win.size.y), win.end, Vector2(win.end.x - win_w * 0.3, floor_y + 60 * u), Vector2(win.position.x - win_w * 0.6, floor_y + 60 * u)]),
		PackedColorArray([glow, glow, Color(1, 1, 1, 0), Color(1, 1, 1, 0)]))

	match place:
		"lina": _props_lina(w, h, u, floor_y)
		"steve": _props_steve(w, h, u, floor_y)
		"cherry": _props_cherry(w, h, u, floor_y)
		"jack": _props_jack(w, h, u, floor_y)

	# นาฬิกาแขวน
	var clock := Vector2(w * 0.52, h * 0.12)
	if place == "jack":
		clock.x = w * 0.48
	draw_circle(clock, 30 * u, Color.WHITE)
	draw_arc(clock, 30 * u, 0, TAU, 32, Color("333333"), 4 * u)
	var a := _t * 0.2
	draw_line(clock, clock + Vector2(cos(a), sin(a)) * 22 * u, Color("333333"), 3 * u)
	draw_line(clock, clock + Vector2(cos(a / 12.0 - 1.2), sin(a / 12.0 - 1.2)) * 14 * u, Color("333333"), 4 * u)


func _plant(base: Vector2, u: float, sc := 1.0) -> void:
	var k := u * sc
	_box(Rect2(base + Vector2(-30, -60) * k, Vector2(60, 60) * k), Color("c96f3b"), 6 * k)
	for i in 7:
		var ang := -PI / 2 + (i - 3) * 0.32 + sin(_t * 0.8 + i) * 0.03
		var tip := base + Vector2(0, -60 * k) + Vector2(cos(ang), sin(ang)) * (110 + (i % 3) * 25) * k
		draw_line(base + Vector2(0, -60 * k), tip, Color("3f8f52"), 5 * k, true)
		draw_circle(tip, 16 * k, Color("4fae63"))


func _props_lina(w: float, h: float, u: float, fy: float) -> void:
	# ตู้เอกสาร (สำคัญ!)
	var cab := Rect2(w * 0.04, fy - 320 * u, 170 * u, 320 * u)
	_box(cab, Color("8d97a6"), 6 * u)
	for i in 4:
		var d := Rect2(cab.position.x + 12 * u, cab.position.y + 12 * u + i * 76 * u, cab.size.x - 24 * u, 66 * u)
		_box(d, Color("a7b1bf"), 4 * u)
		_box(Rect2(d.position.x + d.size.x / 2 - 24 * u, d.position.y + 14 * u, 48 * u, 10 * u), Color("5d6673"), 3 * u)
	var kh := Vector2(cab.position.x + cab.size.x / 2, cab.position.y + 50 * u)
	var pulse := 0.5 + 0.5 * sin(_t * 3.0)
	draw_circle(kh, (10 + 6 * pulse) * u, Color(1, 0.85, 0.2, 0.25 * pulse))
	draw_circle(kh, 5 * u, Color("2b2b2b"))
	draw_rect(Rect2(kh.x - 2 * u, kh.y, 4 * u, 9 * u), Color("2b2b2b"))
	# กรอบรูปบนผนัง
	_box(Rect2(w * 0.30, h * 0.14, 120 * u, 90 * u), Color("ffffff"), 4 * u)
	_grad(Rect2(w * 0.30 + 8 * u, h * 0.14 + 8 * u, 104 * u, 74 * u), Color("f7c873"), Color("e07a5f"))
	_plant(Vector2(w * 0.95, fy), u)


func _props_steve(w: float, h: float, u: float, fy: float) -> void:
	# ชั้นแฟ้ม
	var sh := Rect2(w * 0.04, h * 0.16, 230 * u, 260 * u)
	_box(sh, Color("8b5e3c"), 6 * u)
	var cols := [Color("c0392b"), Color("2e86c1"), Color("27ae60"), Color("f1c40f"), Color("8e44ad"), Color("e67e22")]
	for r in 3:
		draw_rect(Rect2(sh.position.x + 8 * u, sh.position.y + (r + 1) * 84 * u - 6 * u, sh.size.x - 16 * u, 6 * u), Color("6b4428"))
		for c in 8:
			draw_rect(Rect2(sh.position.x + 14 * u + c * 26 * u, sh.position.y + r * 84 * u + 16 * u, 20 * u, 62 * u), cols[(c + r * 2) % cols.size()])
	# ปฏิทิน
	_box(Rect2(w * 0.34, h * 0.15, 90 * u, 110 * u), Color("ffffff"), 4 * u)
	draw_rect(Rect2(w * 0.34, h * 0.15, 90 * u, 26 * u), Color("c0392b"))
	_plant(Vector2(w * 0.96, fy), u, 0.8)


func _props_cherry(w: float, h: float, u: float, fy: float) -> void:
	# ป้ายบริษัทบนผนัง
	var sign_r := Rect2(w * 0.08, h * 0.13, 300 * u, 80 * u)
	_box(sign_r, Color("2f6f5e"), 10 * u)
	var f := get_theme_default_font()
	draw_string(f, sign_r.position + Vector2(24 * u, 54 * u), "BRIGHT OFFICE Co.", HORIZONTAL_ALIGNMENT_LEFT, -1, int(30 * u), Color.WHITE)
	_plant(Vector2(w * 0.05, fy), u, 1.2)
	_plant(Vector2(w * 0.95, fy), u, 1.0)
	# โซฟารอ
	_box(Rect2(w * 0.62, fy - 110 * u, 260 * u, 90 * u), Color("e9a3b8"), 20 * u)
	_box(Rect2(w * 0.62, fy - 160 * u, 260 * u, 70 * u), Color("dc8aa3"), 20 * u)


func _props_jack(w: float, h: float, u: float, fy: float) -> void:
	# บอร์ดประกาศ
	var nb := Rect2(w * 0.44, h * 0.24, 220 * u, 150 * u)
	_box(nb, Color("c79a6a"), 6 * u)
	var notes := [Color("fff176"), Color("80deea"), Color("f48fb1"), Color("a5d6a7")]
	for i in 6:
		var p := nb.position + Vector2(14 + (i % 3) * 68, 14 + int(i / 3) * 66) * u
		draw_rect(Rect2(p, Vector2(56, 52) * u), notes[i % 4])
		draw_circle(p + Vector2(28, 6) * u, 4 * u, Color("c0392b"))
	# ตู้เย็น
	var fr := Rect2(w * 0.86, fy - 340 * u, 150 * u, 340 * u)
	_box(fr, Color("eef2f5"), 10 * u)
	draw_line(Vector2(fr.position.x, fr.position.y + 120 * u), Vector2(fr.end.x, fr.position.y + 120 * u), Color("c5ccd3"), 3 * u)
	_box(Rect2(fr.position.x + 16 * u, fr.position.y + 40 * u, 10 * u, 50 * u), Color("9aa4ad"), 4 * u)
	# เครื่องชงกาแฟบนเคาน์เตอร์ข้างหลัง
	_box(Rect2(w * 0.66, fy - 170 * u, 220 * u, 170 * u), Color("8b6b4e"), 6 * u)
	var cm := Rect2(w * 0.69, fy - 290 * u, 110 * u, 120 * u)
	_box(cm, Color("2d2d2d"), 10 * u)
	draw_circle(cm.position + Vector2(55, 34) * u, 12 * u, Color("e74c3c"))
	_box(Rect2(cm.position.x + 40 * u, cm.position.y + 80 * u, 30 * u, 36 * u), Color("ffffff"), 4 * u)
	# ไอน้ำ
	for i in 3:
		var y := fmod(_t * 30.0 + i * 20.0, 60.0)
		draw_circle(cm.position + Vector2(55, -10 - y) * u, (6 + y * 0.1) * u, Color(1, 1, 1, 0.35 * (1.0 - y / 60.0)))


func _draw_front(w: float, h: float, u: float) -> void:
	# โต๊ะด้านหน้าตัวละคร
	var top := focus.position.y + focus.size.y * 0.80
	var left := focus.position.x - 30 * u
	var right := focus.end.x + 30 * u
	var col := Color("6f4e37")
	match place:
		"lina": col = Color("f2f2f2")
		"cherry": col = Color("2f6f5e")
		"jack": col = Color("8b6b4e")
	var bottom: float = min(h + 20 * u, focus.end.y + 30 * u)
	_box(Rect2(left, top, right - left, bottom - top), col.darkened(0.15), 8 * u)
	_box(Rect2(left - 10 * u, top - 18 * u, right - left + 20 * u, 26 * u), col, 8 * u)
	match place:
		"lina":
			# จอคอมพิวเตอร์และเอกสาร
			_box(Rect2(right - 180 * u, top - 120 * u, 150 * u, 100 * u), Color("2b2f36"), 8 * u)
			_box(Rect2(right - 172 * u, top - 112 * u, 134 * u, 84 * u), Color("5ba4e6"), 4 * u)
			draw_rect(Rect2(right - 115 * u, top - 20 * u, 20 * u, 6 * u), Color("2b2f36"))
			draw_rect(Rect2(left + 40 * u, top - 26 * u, 90 * u, 10 * u), Color("ffffff"))
			draw_rect(Rect2(left + 46 * u, top - 34 * u, 90 * u, 8 * u), Color("f5f5f5"))
		"steve":
			for i in 6:
				draw_rect(Rect2(left + 30 * u, top - 20 * u - i * 12 * u, 110 * u, 10 * u), Color("fdfdfd") if i % 2 == 0 else Color("eeeeee"))
			# แก้วกาแฟใบใหญ่
			_box(Rect2(right - 110 * u, top - 70 * u, 56 * u, 64 * u), Color("c0392b"), 8 * u)
			draw_arc(Vector2(right - 50 * u, top - 40 * u), 16 * u, -PI / 2, PI / 2, 12, Color("c0392b"), 7 * u)
			# เครื่องคิดเลข
			_box(Rect2(left + 170 * u, top - 40 * u, 70 * u, 30 * u), Color("444444"), 4 * u)
		"cherry":
			var f := get_theme_default_font()
			draw_string(f, Vector2(left + 30 * u, top + 60 * u), "RECEPTION", HORIZONTAL_ALIGNMENT_LEFT, -1, int(34 * u), Color(1, 1, 1, 0.85))
			_box(Rect2(right - 120 * u, top - 46 * u, 70 * u, 38 * u), Color("333333"), 6 * u)
			_plant(Vector2(left + 60 * u, top - 4 * u), u, 0.45)
		"jack":
			for i in 3:
				_box(Rect2(left + 40 * u + i * 70 * u, top - 50 * u, 44 * u, 46 * u), [Color("ffffff"), Color("f6c445"), Color("5ba4e6")][i], 8 * u)
