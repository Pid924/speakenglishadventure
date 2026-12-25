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
	# บ้านพักไม้ริมทะเลสาบ
	"lobby": [Color("d9a868"), Color("b07a43")],
	"room": [Color("e6c393"), Color("c69a62")],
	"kitchen": [Color("e3c08e"), Color("bf925a")],
	"backdoor": [Color("cf9d62"), Color("a5733f")],
}
const LODGE := ["lobby", "room", "kitchen", "backdoor"]
const OUTDOOR := ["porch", "lake", "boathouse"]
const CALL := ["call_cafe", "call_park", "call_street", "call_tree", "call_home", "call_porch", "call_living", "call_lake"]   # เรื่องที่ 3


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
	if place in OUTDOOR:
		_draw_outdoor(w, full_h, u, floor_y)
		return
	if place in CALL:
		_draw_call(w, full_h, u, floor_y)
		return
	var wc: Array = WALL[place]
	_grad(Rect2(0, 0, w, floor_y), wc[0], wc[1])
	if place in LODGE:
		# ผนังไม้ซุง
		var log_h := 34 * u
		for i in int(floor_y / log_h) + 1:
			draw_line(Vector2(0, i * log_h), Vector2(w, i * log_h), Color(0.35, 0.2, 0.08, 0.25), 2 * u)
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
	if place in LODGE:
		_box(win.grow(10 * u), Color("6b4428"), 6 * u)
		_lake_view(win, u)
		_window_cross(win, u, Color("6b4428"))
		_lodge_props(w, h, u, floor_y)
		return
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


func _window_cross(win: Rect2, u: float, col: Color) -> void:
	draw_line(Vector2(win.position.x + win.size.x / 2, win.position.y), Vector2(win.position.x + win.size.x / 2, win.end.y), col, 6 * u)
	draw_line(Vector2(win.position.x, win.position.y + win.size.y / 2), Vector2(win.end.x, win.position.y + win.size.y / 2), col, 6 * u)


# วิวทะเลสาบยามเช้ามีหมอก ต้นสน และโรงเก็บเรือ
func _lake_view(r: Rect2, u: float) -> void:
	_grad(Rect2(r.position, Vector2(r.size.x, r.size.y * 0.55)), Color("b8c7d4"), Color("dfe6ea"))
	var wy := r.position.y + r.size.y * 0.55
	_grad(Rect2(r.position.x, wy, r.size.x, r.size.y * 0.45), Color("7f97ad"), Color("5c7690"))
	var x := r.position.x
	var k := 0
	while x < r.end.x:
		var th := (40.0 + (k * 23) % 35) * u
		var tw := 22.0 * u
		var base := wy + 2 * u
		draw_colored_polygon(PackedVector2Array([Vector2(x + tw / 2, base - th), Vector2(min(x + tw, r.end.x), base), Vector2(x, base)]), Color("3d5a4a"))
		x += tw * 0.8
		k += 1
	# โรงเก็บเรือเล็กๆ ริมน้ำ
	var bh := Rect2(r.position.x + r.size.x * 0.62, wy - 22 * u, 44 * u, 24 * u)
	draw_rect(bh, Color("6b4a2f"))
	draw_colored_polygon(PackedVector2Array([bh.position + Vector2(-4 * u, 0), Vector2(bh.end.x + 4 * u, bh.position.y), Vector2(bh.position.x + bh.size.x / 2, bh.position.y - 16 * u)]), Color("4e3420"))
	var lit := 0.55 + 0.45 * sin(_t * 1.3)
	draw_rect(Rect2(bh.position.x + 16 * u, bh.position.y + 7 * u, 10 * u, 9 * u), Color(1, 0.85, 0.45, lit))
	for i in 3:
		var yy := wy + (10 + i * 12) * u
		var o := sin(_t * 0.9 + i) * 8 * u
		draw_line(Vector2(r.position.x + 12 * u + o, yy), Vector2(r.position.x + r.size.x * 0.4 + o, yy), Color(1, 1, 1, 0.25), 2 * u)
	# หมอก
	draw_rect(Rect2(r.position.x, wy - 14 * u, r.size.x, 18 * u), Color(1, 1, 1, 0.18 + 0.06 * sin(_t * 0.5)))


func _lodge_props(w: float, h: float, u: float, fy: float) -> void:
	match place:
		"lobby":
			# แผงกุญแจทองเหลือง
			var kb := Rect2(w * 0.05, h * 0.16, 200 * u, 150 * u)
			_box(kb, Color("5e3b22"), 6 * u)
			for i in 8:
				var p := kb.position + Vector2(26 + (i % 4) * 46, 36 + int(i / 4) * 64) * u
				draw_circle(p, 5 * u, Color("2b1a0e"))
				var swing := sin(_t * 1.2 + i) * 0.06
				var kp := p + Vector2(sin(swing), cos(swing)) * 26 * u
				draw_line(p, kp, Color("d4a843"), 3 * u)
				draw_circle(kp, 7 * u, Color("d4a843") if i != 5 else Color(0, 0, 0, 0))
			# บันได
			for i in 7:
				_box(Rect2(w * 0.30 + i * 24 * u, fy - (i + 1) * 40 * u, 60 * u, 40 * u), Color("8b5a2b").lightened(i * 0.02), 2 * u)
			draw_line(Vector2(w * 0.30, fy - 70 * u), Vector2(w * 0.30 + 7 * 24 * u + 40 * u, fy - 7 * 40 * u - 60 * u), Color("4e2f17"), 6 * u)
		"room":
			# เตียงแทบไม่ได้นอน + โต๊ะข้างเตียงมีมือถือ
			var bed := Rect2(w * 0.04, fy - 120 * u, 300 * u, 120 * u)
			_box(Rect2(bed.position.x, bed.position.y - 80 * u, 30 * u, 200 * u), Color("6b4428"), 4 * u)
			_box(bed, Color("f2efe8"), 10 * u)
			_box(Rect2(bed.position.x + 40 * u, bed.position.y - 18 * u, 90 * u, 40 * u), Color("ffffff"), 14 * u)
			_box(Rect2(bed.position.x + 140 * u, bed.position.y + 8 * u, 160 * u, 100 * u), Color("7a96b8"), 8 * u)
			var st := Rect2(bed.end.x + 20 * u, fy - 90 * u, 80 * u, 90 * u)
			_box(st, Color("8b5e3c"), 4 * u)
			_box(Rect2(st.position.x + 24 * u, st.position.y - 8 * u, 34 * u, 8 * u), Color("1d1d1f"), 2 * u)
			var gl := 0.5 + 0.5 * sin(_t * 2.5)
			draw_rect(Rect2(st.position.x + 27 * u, st.position.y - 7 * u, 28 * u, 5 * u), Color(0.5, 0.75, 1, 0.4 + 0.5 * gl))
			# กระเป๋าเดินทาง
			_box(Rect2(w * 0.90, fy - 110 * u, 70 * u, 110 * u), Color("b04a3a"), 8 * u)
		"kitchen":
			# ชั้นวางถ้วย + กาน้ำ
			var sh := Rect2(w * 0.05, h * 0.20, 240 * u, 14 * u)
			draw_rect(sh, Color("6b4428"))
			for i in 5:
				_box(Rect2(sh.position.x + 14 * u + i * 44 * u, sh.position.y - 34 * u, 32 * u, 34 * u), [Color("e9e2d0"), Color("9fc1d9"), Color("e9e2d0"), Color("d98f6b"), Color("e9e2d0")][i], 6 * u)
			_box(Rect2(w * 0.05, fy - 150 * u, 260 * u, 150 * u), Color("8b5e3c"), 6 * u)
			_box(Rect2(w * 0.05 + 30 * u, fy - 200 * u, 70 * u, 50 * u), Color("3a3a3a"), 20 * u)
			for i in 3:
				var y := fmod(_t * 26.0 + i * 18.0, 54.0)
				draw_circle(Vector2(w * 0.05 + 65 * u, fy - 210 * u - y * u), (5 + y * 0.1) * u, Color(1, 1, 1, 0.35 * (1.0 - y / 54.0)))
		"backdoor":
			# ประตูหลังบ้าน + ไฟฉายแขวน + รองเท้าบูทเปื้อนโคลนสองคู่
			var d := Rect2(w * 0.08, fy - 330 * u, 150 * u, 330 * u)
			_box(d, Color("6b4428"), 4 * u)
			_box(Rect2(d.position.x + 20 * u, d.position.y + 24 * u, 110 * u, 110 * u), Color("9fb3c4"), 4 * u)
			draw_circle(Vector2(d.end.x - 22 * u, d.position.y + 180 * u), 7 * u, Color("d4a843"))
			_box(Rect2(d.end.x + 30 * u, fy - 250 * u, 18 * u, 60 * u), Color("2d2d2d"), 4 * u)
			for i in 2:
				var bx := d.end.x + 30 * u + i * 110 * u
				var big := i == 0
				var bw := (46.0 if big else 34.0) * u
				var bh := (80.0 if big else 62.0) * u
				for j in 2:
					var r := Rect2(bx + j * (bw + 4 * u), fy - bh, bw, bh)
					_box(r, Color("2f3a2c") if big else Color("4a3b2a"), 6 * u)
					draw_rect(Rect2(r.position.x, r.end.y - 22 * u, r.size.x, 22 * u), Color("6e5235", 0.9))
					draw_circle(Vector2(r.position.x + r.size.x * 0.4, r.end.y - 30 * u), 6 * u, Color("6e5235", 0.8))
	_plant(Vector2(w * 0.96, fy), u, 0.7)


# ข้างนอก: ระเบียง ริมทะเลสาบ และโรงเก็บเรือ
func _draw_outdoor(w: float, full_h: float, u: float, fy: float) -> void:
	_grad(Rect2(0, 0, w, fy * 0.62), Color("aab9c8"), Color("e3e7e6"))
	var wy := fy * 0.62
	_grad(Rect2(0, wy, w, fy - wy), Color("7d95ab"), Color("56708a"))
	# ป่าสนฝั่งตรงข้าม
	var x := -20.0 * u
	var k := 0
	while x < w:
		var th := (90.0 + (k * 37) % 70) * u
		var tw := 50.0 * u
		draw_colored_polygon(PackedVector2Array([Vector2(x + tw / 2, wy - th), Vector2(x + tw, wy + 2), Vector2(x, wy + 2)]), Color("34503f").lerp(Color("2b4235"), fmod(k * 0.37, 1.0)))
		x += tw * 0.75
		k += 1
	draw_rect(Rect2(0, wy - 26 * u, w, 30 * u), Color(1, 1, 1, 0.20 + 0.05 * sin(_t * 0.4)))
	for i in 5:
		var yy := wy + (16 + i * 22) * u
		var o := sin(_t * 0.8 + i * 1.7) * 20 * u
		draw_line(Vector2(w * (0.1 + i * 0.13) + o, yy), Vector2(w * (0.3 + i * 0.13) + o, yy), Color(1, 1, 1, 0.22), 2 * u)
	match place:
		"porch":
			# พื้นระเบียงไม้ + เสา + เก้าอี้
			_grad(Rect2(0, fy, w, full_h - fy), Color("9a6a3d"), Color("6e4a2a"))
			for i in int(w / (60 * u)) + 1:
				draw_line(Vector2(0, fy + i * 14 * u), Vector2(w, fy + i * 14 * u), Color(0, 0, 0, 0.08), 2)
			draw_rect(Rect2(w * 0.02, 0, 36 * u, fy), Color("7a4f2c"))
			draw_rect(Rect2(w * 0.95, 0, 36 * u, fy), Color("7a4f2c"))
			draw_rect(Rect2(0, 0, w, 40 * u), Color("6b4428"))
			_box(Rect2(w * 0.82, fy - 120 * u, 110 * u, 120 * u), Color("8b5a2b"), 8 * u)
		"lake", "boathouse":
			# ทางเดินดิน/ท่าเรือไม้ริมทะเลสาบ
			_grad(Rect2(0, fy, w, full_h - fy), Color("7b6a4f"), Color("5a4b36"))
			if place == "lake":
				for i in 6:
					var fx := w * (0.15 + i * 0.13)
					_ell_fp(Vector2(fx, fy + (20 + (i % 2) * 18) * u), u)
			else:
				# โรงเก็บเรือไม้ มีแสงลอดหน้าต่าง
				var bh := Rect2(w * 0.04, fy - 330 * u, 360 * u, 330 * u)
				draw_colored_polygon(PackedVector2Array([bh.position + Vector2(-20 * u, 0), Vector2(bh.end.x + 20 * u, bh.position.y), Vector2(bh.position.x + bh.size.x / 2, bh.position.y - 120 * u)]), Color("4e3420"))
				draw_rect(bh, Color("6b4a2f"))
				for i in int(bh.size.x / (30 * u)):
					draw_line(Vector2(bh.position.x + i * 30 * u, bh.position.y), Vector2(bh.position.x + i * 30 * u, bh.end.y), Color(0, 0, 0, 0.15), 2 * u)
				_box(Rect2(bh.position.x + 120 * u, bh.end.y - 200 * u, 120 * u, 200 * u), Color("3e2a18"), 4 * u)
				var lit := 0.6 + 0.4 * sin(_t * 1.4)
				_box(Rect2(bh.position.x + 270 * u, bh.position.y + 70 * u, 60 * u, 50 * u), Color(1, 0.85, 0.45, lit), 4 * u)
				_box(Rect2(bh.position.x + 170 * u, bh.end.y - 110 * u, 22 * u, 34 * u), Color("8a8f96"), 4 * u)   # แม่กุญแจ


# ======================= เรื่องที่ 3: สายโทรศัพท์ปริศนา =======================
func _tree(b: Vector2, u: float, sc: float, col: Color) -> void:
	var k := u * sc
	draw_rect(Rect2(b.x - 10 * k, b.y - 110 * k, 20 * k, 110 * k), Color("7a5534"))
	var o := sin(_t * 0.8 + b.x) * 3 * k
	for p in [Vector2(-42, -130), Vector2(42, -134), Vector2(0, -180), Vector2(0, -120)]:
		draw_circle(b + p * k + Vector2(o, 0), 52 * k, col.darkened(0.06) if p.x < 0 else col)


func _cloud(p: Vector2, u: float) -> void:
	for d in [Vector2(-34, 4), Vector2(0, -10), Vector2(34, 4), Vector2(8, 8)]:
		draw_circle(p + d * u, 26 * u, Color(1, 1, 1, 0.85))


# บ้านของเบน สองชั้นสีฟ้า · night = เปิดไฟตอนค่ำ มีเงาคุณปู่ตรงหน้าต่าง
func _house(r: Rect2, u: float, night: bool, grandpa := true) -> void:
	var wall := Color("8fb6d6") if not night else Color("58719a")
	draw_colored_polygon(PackedVector2Array([r.position + Vector2(-24 * u, 0), Vector2(r.end.x + 24 * u, r.position.y), Vector2(r.position.x + r.size.x * 0.5, r.position.y - 110 * u)]), Color("a5533f") if not night else Color("5e3338"))
	draw_rect(r, wall)
	var n := int(r.size.y / (22 * u))
	for i in n:
		draw_line(Vector2(r.position.x, r.position.y + i * 22 * u), Vector2(r.end.x, r.position.y + i * 22 * u), Color(0, 0, 0, 0.07), 2 * u)
	var glass := Color("d8ecf7") if not night else Color(1, 0.83, 0.5)
	for row in 2:
		for col in 2:
			if row == 1 and col == 1:
				continue
			var g := Rect2(r.position.x + r.size.x * (0.10 + col * 0.52), r.position.y + r.size.y * (0.10 + row * 0.46), r.size.x * 0.28, r.size.y * 0.27)
			_box(g.grow(7 * u), Color("ffffff") if not night else Color("c9cfdf"), 3 * u)
			draw_rect(g, glass)
			if night and row == 1 and grandpa:
				# คุณปู่ตัวกลม เคราขาว
				var c := Vector2(g.get_center().x, g.end.y)
				var q := g.size.y / 100.0
				draw_colored_polygon(PackedVector2Array([c + Vector2(-36, 0) * q, c + Vector2(-32, -30) * q, c + Vector2(-14, -44) * q, c + Vector2(14, -44) * q, c + Vector2(32, -30) * q, c + Vector2(36, 0) * q]), Color("4f7a5a"))
				draw_circle(c + Vector2(0, -58) * q, 20 * q, Color("efc2a2"))
				draw_colored_polygon(PackedVector2Array([c + Vector2(-19, -56) * q, c + Vector2(19, -56) * q, c + Vector2(13, -32) * q, c + Vector2(0, -20) * q, c + Vector2(-13, -32) * q]), Color("f7f5f0"))
				draw_circle(c + Vector2(-7, -63) * q, 2.4 * q, Color("33302e"))
				draw_circle(c + Vector2(7, -63) * q, 2.4 * q, Color("33302e"))
			else:
				draw_line(Vector2(g.get_center().x, g.position.y), Vector2(g.get_center().x, g.end.y), Color.WHITE, 4 * u)
	var d := Rect2(r.position.x + r.size.x * 0.62, r.end.y - r.size.y * 0.40, r.size.x * 0.24, r.size.y * 0.40)
	_box(d.grow(6 * u), Color("ffffff") if not night else Color("c9cfdf"), 3 * u)
	draw_rect(d, Color("c8553d"))
	draw_circle(Vector2(d.end.x - 12 * u, d.get_center().y), 5 * u, Color("f2c14e"))


func _fence(w: float, y: float, u: float, col: Color) -> void:
	draw_rect(Rect2(0, y - 52 * u, w, 8 * u), col.darkened(0.08))
	draw_rect(Rect2(0, y - 24 * u, w, 8 * u), col.darkened(0.08))
	for i in int(w / (34 * u)) + 1:
		var x := i * 34 * u
		draw_colored_polygon(PackedVector2Array([Vector2(x, y), Vector2(x, y - 62 * u), Vector2(x + 10 * u, y - 74 * u), Vector2(x + 20 * u, y - 62 * u), Vector2(x + 20 * u, y)]), col)


func _draw_call(w: float, full_h: float, u: float, fy: float) -> void:
	match place:
		"call_cafe":
			_grad(Rect2(0, 0, w, fy), Color("c9785a"), Color("a95c42"))
			var bh := 26.0 * u
			for r in int(fy / bh) + 1:
				draw_line(Vector2(0, r * bh), Vector2(w, r * bh), Color(1, 0.9, 0.8, 0.16), 2 * u)
				for i in int(w / (64 * u)) + 1:
					var bx := (i * 64 + (r % 2) * 32) * u
					draw_line(Vector2(bx, r * bh), Vector2(bx, (r + 1) * bh), Color(1, 0.9, 0.8, 0.12), 2 * u)
			_grad(Rect2(0, fy, w, full_h - fy), Color("7a573d"), Color("533a29"))
			for i in 2:
				var win := Rect2(w * (0.05 + i * 0.52), fy * 0.24, w * 0.38, fy * 0.40)
				_box(win.grow(9 * u), Color("4a2f20"), 6 * u)
				_grad(win, Color("a8d8f0"), Color("e9f3dc"))
				draw_rect(Rect2(win.position.x, win.end.y - 34 * u, win.size.x, 34 * u), Color("b9bdc4"))
				for k in 3:
					var tx := win.position.x + win.size.x * (0.18 + k * 0.32)
					draw_rect(Rect2(tx - 4 * u, win.end.y - 80 * u, 8 * u, 50 * u), Color("7a5534"))
					draw_circle(Vector2(tx, win.end.y - 98 * u), 34 * u, Color("7fb069"))
				_window_cross(win, u, Color("4a2f20"))
			for i in 3:
				var lp := Vector2(w * (0.10 + i * 0.39), fy * 0.17)
				draw_line(Vector2(lp.x, 0), lp, Color("2b211b"), 3 * u)
				draw_circle(lp + Vector2(0, 14 * u), 46 * u, Color(1, 0.85, 0.5, 0.13))
				draw_colored_polygon(PackedVector2Array([lp + Vector2(-10, -12) * u, lp + Vector2(10, -12) * u, lp + Vector2(28, 14) * u, lp + Vector2(-28, 14) * u]), Color("2f8f8b"))
				draw_circle(lp + Vector2(0, 17 * u), 9 * u, Color("fff0c2"))
			_plant(Vector2(34 * u, fy), u, 0.9)
		"call_park":
			_grad(Rect2(0, 0, w, fy), Color("8fd0f2"), Color("e4f5ee"))
			for i in 4:
				_cloud(Vector2(fposmod(w * (0.12 + i * 0.29) + _t * 6 * u, w + 160 * u) - 80 * u, fy * (0.24 + (i % 2) * 0.12)), u)
			for i in int(w / (130 * u)) + 2:
				_tree(Vector2(i * 130 * u, fy * 0.80), u, 0.95 + (i % 3) * 0.12, [Color("6fae5a"), Color("83bd63"), Color("5f9f58")][i % 3])
			_grad(Rect2(0, fy * 0.76, w, full_h - fy * 0.76), Color("93cc6a"), Color("5b9a48"))
			# ประตูฟุตบอล + ลูกบอล
			var g := Rect2(16 * u, fy - 190 * u, 250 * u, 170 * u)
			for i in 9:
				draw_line(Vector2(g.position.x + i * g.size.x / 8, g.position.y), Vector2(g.position.x + i * g.size.x / 8, g.end.y), Color(1, 1, 1, 0.4), 2 * u)
			for i in 6:
				draw_line(Vector2(g.position.x, g.position.y + i * g.size.y / 6), Vector2(g.end.x, g.position.y + i * g.size.y / 6), Color(1, 1, 1, 0.4), 2 * u)
			draw_polyline(PackedVector2Array([Vector2(g.position.x, g.end.y), g.position, Vector2(g.end.x, g.position.y), g.end]), Color.WHITE, 9 * u)
			var b := Vector2(74 * u, fy + 40 * u - absf(sin(_t * 2.6)) * 34 * u)
			draw_circle(b, 26 * u, Color.WHITE)
			draw_circle(b, 9 * u, Color("22262e"))
			for i in 5:
				draw_circle(b + Vector2(cos(i * TAU / 5), sin(i * TAU / 5)) * 21 * u, 5 * u, Color("22262e"))
			# ชิงช้า
			var sx := w * 0.74
			draw_line(Vector2(sx, fy - 190 * u), Vector2(sx + 210 * u, fy - 190 * u), Color("d6533c"), 9 * u)
			for i in 2:
				draw_line(Vector2(sx + i * 210 * u, fy - 190 * u), Vector2(sx + (i * 250 - 20) * u, fy - 20 * u), Color("d6533c"), 9 * u)
				var a := sin(_t * 1.5 + i) * 0.22
				var top := Vector2(sx + (60 + i * 86) * u, fy - 190 * u)
				var e := top + Vector2(sin(a), cos(a)) * 120 * u
				draw_line(top + Vector2(-14 * u, 0), e + Vector2(-14 * u, 0), Color("555b66"), 2 * u)
				draw_line(top + Vector2(14 * u, 0), e + Vector2(14 * u, 0), Color("555b66"), 2 * u)
				_box(Rect2(e.x - 22 * u, e.y, 44 * u, 8 * u), Color("3d6fb0"), 3 * u)
		"call_living":
			_grad(Rect2(0, 0, w, fy), Color("e9d9b6"), Color("dcc698"))
			for i in int(w / (46 * u)) + 1:
				draw_line(Vector2(i * 46 * u, 0), Vector2(i * 46 * u, fy), Color(1, 1, 1, 0.22), 9 * u)
			_grad(Rect2(0, fy, w, full_h - fy), Color("a9774a"), Color("7d5430"))
			draw_rect(Rect2(0, fy - 16 * u, w, 18 * u), Color("fbf5e6"))
			# รูปคุณปู่ตกปลากับ Walter
			var pf := Rect2(22 * u, fy * 0.20, 156 * u, 116 * u)
			_box(pf, Color("8a5a2f"), 4 * u)
			var pin := pf.grow(-10 * u)
			_grad(pin, Color("aee0f2"), Color("5f9fc4"))
			for k in 2:
				var pc := pin.position + Vector2(pin.size.x * (0.30 + k * 0.42), pin.size.y)
				var rr := (24.0 if k == 0 else 22.0) * u
				draw_circle(pc + Vector2(0, -8 * u), rr, Color("4f7a5a") if k == 0 else Color("7d5f3c"))
				draw_circle(pc + Vector2(0, -42 * u), 13 * u, Color("f3c7a8") if k == 0 else Color("d9a27c"))
				if k == 0:
					draw_colored_polygon(PackedVector2Array([pc + Vector2(-13, -42) * u, pc + Vector2(13, -42) * u, pc + Vector2(0, -14) * u]), Color("f7f5f0"))
				else:
					_box(Rect2(pc.x - 19 * u, pc.y - 54 * u, 38 * u, 6 * u), Color("b9a676"), 3 * u)
					_box(Rect2(pc.x - 11 * u, pc.y - 64 * u, 22 * u, 12 * u), Color("b9a676"), 3 * u)
					_box(Rect2(pc.x - 9 * u, pc.y - 40 * u, 18 * u, 5 * u), Color("8f8c88"), 2 * u)
			# หน้าต่าง + ชั้นหนังสือ
			var lw := Rect2(w * 0.60, fy * 0.20, w * 0.30, fy * 0.36)
			_box(lw.grow(9 * u), Color("fbf5e6"), 4 * u)
			_grad(lw, Color("a8d8f0"), Color("dff0d2"))
			_window_cross(lw, u, Color("fbf5e6"))
			var bs := Rect2(14 * u, fy * 0.50, 170 * u, fy * 0.50)
			_box(bs, Color("7b4f2a"), 5 * u)
			for r in 3:
				var sy := bs.position.y + (r + 1) * bs.size.y / 3 - 8 * u
				draw_rect(Rect2(bs.position.x + 8 * u, bs.position.y + r * bs.size.y / 3 + 8 * u, bs.size.x - 16 * u, bs.size.y / 3 - 14 * u), Color("55351b"))
				for i in 8:
					var bk := (36.0 + (i * 13 + r * 7) % 20) * u
					bk = min(bk, bs.size.y / 3 - 18 * u)
					draw_rect(Rect2(bs.position.x + (14 + i * 18) * u, sy - bk, 15 * u, bk), [Color("c8553d"), Color("3d6fb0"), Color("e0b64a"), Color("5f9f58"), Color("8a4fc0")][(i + r * 2) % 5])
			# โคมไฟตั้งพื้น
			var fl := Vector2(w * 0.94, fy * 0.44)
			draw_circle(fl, 80 * u, Color(1, 0.86, 0.5, 0.18))
			draw_rect(Rect2(fl.x - 4 * u, fl.y, 8 * u, fy - fl.y), Color("6b4425"))
			draw_colored_polygon(PackedVector2Array([fl + Vector2(-24, -30) * u, fl + Vector2(24, -30) * u, fl + Vector2(42, 24) * u, fl + Vector2(-42, 24) * u]), Color("ffe3a3"))
			# เก้าอี้นวมหลังตัวละคร
			var ac := focus.get_center().x
			_box(Rect2(ac - 210 * u, fy - 270 * u, 420 * u, 300 * u), Color("a5533f"), 66 * u)
			_box(Rect2(ac - 176 * u, fy - 240 * u, 352 * u, 250 * u), Color("bd6a52"), 50 * u)
		"call_lake":
			_grad(Rect2(0, 0, w, fy), Color("8fc9ea"), Color("fdeccf"))
			_cloud(Vector2(w * 0.30, fy * 0.22), u)
			_cloud(Vector2(w * 0.80, fy * 0.28), u)
			var hz := fy * 0.58
			draw_colored_polygon(PackedVector2Array([Vector2(0, hz), Vector2(w * 0.18, hz - 130 * u), Vector2(w * 0.40, hz)]), Color("8fb0c4"))
			draw_colored_polygon(PackedVector2Array([Vector2(w * 0.28, hz), Vector2(w * 0.55, hz - 170 * u), Vector2(w * 0.86, hz)]), Color("7da2ba"))
			draw_colored_polygon(PackedVector2Array([Vector2(w * 0.66, hz), Vector2(w * 0.88, hz - 120 * u), Vector2(w * 1.1, hz)]), Color("94b5c6"))
			_grad(Rect2(0, hz, w, full_h - hz), Color("7fc0d8"), Color("2f7fa0"))
			for i in 26:
				var wy := hz + (14 + i * 15) * u
				var wx := fposmod(i * 211.0 * u + sin(_t * 0.7 + i) * 22 * u, w)
				_box(Rect2(wx, wy, (40 + i * 3) * u, 3 * u), Color(1, 1, 1, 0.35), 1.5 * u)
			# ฝั่งหญ้า กระท่อมไม้ และรถกระบะสีเขียว
			draw_colored_polygon(PackedVector2Array([Vector2(0, hz - 14 * u), Vector2(300 * u, hz - 6 * u), Vector2(350 * u, hz + 22 * u), Vector2(0, hz + 44 * u)]), Color("7fb562"))
			var cb := Rect2(12 * u, hz - 118 * u, 140 * u, 116 * u)
			draw_rect(cb, Color("9a6638"))
			for i in 6:
				draw_line(Vector2(cb.position.x, cb.position.y + i * 20 * u), Vector2(cb.end.x, cb.position.y + i * 20 * u), Color("6f4522"), 3 * u)
			draw_colored_polygon(PackedVector2Array([cb.position + Vector2(-14, 4) * u, Vector2(cb.end.x + 14 * u, cb.position.y + 4 * u), Vector2(cb.get_center().x, cb.position.y - 58 * u)]), Color("5b3a22"))
			_box(Rect2(cb.position.x + 18 * u, cb.position.y + 30 * u, 42 * u, 38 * u), Color("ffdf94"), 3 * u)
			_box(Rect2(cb.position.x + 86 * u, cb.position.y + 40 * u, 36 * u, 76 * u), Color("5b3a22"), 3 * u)
			for i in 3:
				var pu := fposmod(_t * 0.35 + i * 0.33, 1.0)
				draw_circle(cb.position + Vector2(106 + sin(_t + i) * 6, -50 - pu * 70) * u, (7 + pu * 13) * u, Color(1, 1, 1, 0.5 * (1.0 - pu)))
			var tk := Vector2(172 * u, hz + 8 * u)
			var gr := Color("3f7d4a")
			_box(Rect2(tk.x, tk.y - 38 * u, 128 * u, 30 * u), gr, 6 * u)
			_box(Rect2(tk.x + 58 * u, tk.y - 68 * u, 46 * u, 36 * u), gr, 8 * u)
			_box(Rect2(tk.x + 65 * u, tk.y - 61 * u, 32 * u, 22 * u), Color("d8ecf7"), 4 * u)
			for k in 2:
				draw_circle(tk + Vector2(28 + k * 74, -6) * u, 14 * u, Color("26282c"))
				draw_circle(tk + Vector2(28 + k * 74, -6) * u, 6 * u, Color("b9bdc4"))
			# เรือพายลอยน้ำ
			var bt := Vector2(w * 0.76, hz + 92 * u + sin(_t * 1.2) * 4 * u)
			draw_colored_polygon(PackedVector2Array([bt + Vector2(-86, -16) * u, bt + Vector2(86, -16) * u, bt + Vector2(58, 18) * u, bt + Vector2(-58, 18) * u]), Color("c8553d"))
			draw_line(bt + Vector2(-86, -16) * u, bt + Vector2(86, -16) * u, Color("f3e6c8"), 6 * u)
			# ท่าน้ำไม้
			_grad(Rect2(0, fy, w, full_h - fy), Color("b98a58"), Color("86592f"))
			for i in int(w / (58 * u)) + 1:
				draw_line(Vector2(i * 58 * u, fy), Vector2(i * 58 * u - 20 * u, full_h), Color(0.25, 0.14, 0.05, 0.35), 3 * u)
			draw_rect(Rect2(0, fy - 6 * u, w, 12 * u), Color("9a6b3e"))
			# คันเบ็ด
			draw_line(Vector2(24 * u, fy + 60 * u), Vector2(120 * u, fy - 190 * u), Color("4a3420"), 5 * u, true)
			draw_line(Vector2(120 * u, fy - 190 * u), Vector2(136 * u, fy - 30 * u), Color(1, 1, 1, 0.7), 1.5 * u)
		"call_street", "call_home", "call_porch":
			var night := place != "call_street"
			_grad(Rect2(0, 0, w, fy), Color("2c3568") if night else Color("9ad3f0"), Color("e79a78") if night else Color("eef6ea"))
			if night:
				for i in 26:
					draw_circle(Vector2(fposmod(i * 173.0 * u, w), 70 * u + fposmod(i * 67.0 * u, fy * 0.36)), 1.8 * u, Color(1, 1, 1, 0.45 + 0.4 * sin(_t * 1.5 + i)))
			else:
				_cloud(Vector2(w * 0.40, fy * 0.2), u)
				_cloud(Vector2(w * 0.86, fy * 0.26), u)
			var leaf := Color("3f5f55") if night else Color("78b562")
			_tree(Vector2(w * 0.47, fy - 10 * u), u, 1.35, leaf)
			_tree(Vector2(w * 0.97, fy - 10 * u), u, 1.5, leaf)
			_house(Rect2(26 * u, fy - 370 * u, min(w * 0.72, 350 * u), 360 * u), u, night, place == "call_home")
			if w > 900 * u:
				_house(Rect2(w * 0.60, fy - 330 * u, 330 * u, 320 * u), u * 0.95, night, false)
			draw_rect(Rect2(0, fy - 14 * u, w, 30 * u), leaf.darkened(0.12))
			_fence(w, fy + 8 * u, u, Color("f7f7f4") if not night else Color("a9b0cc"))
			_grad(Rect2(0, fy + 8 * u, w, full_h - fy), Color("cfcac0") if not night else Color("6d6d88"), Color("a8a297") if not night else Color("474861"))
			for i in int(w / (120 * u)) + 1:
				draw_line(Vector2(i * 120 * u, fy + 8 * u), Vector2(i * 120 * u - 50 * u, full_h), Color(0, 0, 0, 0.12), 3 * u)
		"call_tree":
			_grad(Rect2(0, 0, w, fy), Color("c99a62"), Color("a87642"))
			var pw := 74.0 * u
			for i in int(w / pw) + 1:
				draw_line(Vector2(i * pw, 0), Vector2(i * pw, fy), Color(0.3, 0.17, 0.06, 0.35), 3 * u)
				draw_circle(Vector2((i + 0.5) * pw, fposmod(i * 131.0 * u, fy)), 5 * u, Color(0.3, 0.17, 0.06, 0.3))
			_grad(Rect2(0, fy, w, full_h - fy), Color("8a5e35"), Color("5f3f22"))
			for i in 4:
				draw_line(Vector2(0, fy + (14 + i * 34) * u), Vector2(w, fy + (14 + i * 34) * u), Color(0, 0, 0, 0.12), 3 * u)
			# หน้าต่างกลมเห็นใบไม้
			for i in 2:
				var c := Vector2(w * (0.19 + i * 0.62), fy * 0.40)
				draw_circle(c, 98 * u, Color("6b4425"))
				draw_circle(c, 84 * u, Color("bfe6f5"))
				for k in 6:
					var a := k * 1.05 + 0.3
					draw_circle(c + Vector2(cos(a), sin(a)) * (54 + sin(_t + k) * 3) * u, 25 * u, [Color("79b85f"), Color("94cc72")][k % 2])
				draw_line(c + Vector2(-84, 0) * u, c + Vector2(84, 0) * u, Color("6b4425"), 7 * u)
				draw_line(c + Vector2(0, -84) * u, c + Vector2(0, 84) * u, Color("6b4425"), 7 * u)
			# ไฟประดับ
			var prev := Vector2(0, 84 * u)
			var m := int(w / (54 * u)) + 1
			for i in range(1, m + 1):
				var p := Vector2(i * 54 * u, (92 + 20 * sin(i * 0.9)) * u)
				draw_line(prev, p, Color("3b2a1c"), 2 * u)
				var gl := 0.6 + 0.4 * sin(_t * 2.0 + i * 1.7)
				draw_circle(p + Vector2(0, 8 * u), 15 * u, Color(1, 0.85, 0.4, 0.22 * gl))
				draw_circle(p + Vector2(0, 8 * u), 6 * u, [Color("ffd86b"), Color("ff9d76"), Color("9be0c0")][i % 3])
				prev = p
			# กล่องไม้กับกระดานหมากรุก
			var bx := Rect2(14 * u, fy - 116 * u, 200 * u, 130 * u)
			_box(bx, Color("7b4f2a"), 5 * u)
			draw_line(bx.position + Vector2(0, 64 * u), Vector2(bx.end.x, bx.position.y + 64 * u), Color("5a381c"), 4 * u)
			_box(Rect2(bx.position.x + 14 * u, bx.position.y - 12 * u, 172 * u, 14 * u), Color("3f2814"), 3 * u)
			for i in 8:
				draw_rect(Rect2(bx.position.x + (20 + i * 20) * u, bx.position.y - 12 * u, 20 * u, 6 * u), Color("f3e6c8") if i % 2 == 0 else Color("8a5a34"))
			for i in 6:
				var ph := (26.0 + (i * 7) % 18) * u
				var px := bx.position.x + (32 + i * 27) * u
				var pc := Color("f8f1df") if i < 3 else Color("3a2a22")
				draw_colored_polygon(PackedVector2Array([Vector2(px - 9 * u, bx.position.y - 12 * u), Vector2(px + 9 * u, bx.position.y - 12 * u), Vector2(px + 4 * u, bx.position.y - 12 * u - ph), Vector2(px - 4 * u, bx.position.y - 12 * u - ph)]), pc)
				draw_circle(Vector2(px, bx.position.y - 14 * u - ph), 7 * u, pc)


func _ell_fp(c: Vector2, u: float) -> void:
	var pts := PackedVector2Array()
	for i in 16:
		var a := TAU * i / 16
		pts.append(c + Vector2(cos(a) * 9 * u, sin(a) * 5 * u))
	draw_colored_polygon(pts, Color(0.25, 0.18, 0.1, 0.55))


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
	if place in ["room", "backdoor", "lake", "boathouse", "porch", "call_park", "call_street", "call_tree", "call_home", "call_porch", "call_lake"]:
		return
	var col := Color("6f4e37")
	match place:
		"lobby": col = Color("8b5a2b")
		"kitchen": col = Color("a0703f")
		"call_cafe": col = Color("b98352")
		"call_living": col = Color("8a5a34")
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
		"lobby":
			# กระดิ่งและสมุดลงทะเบียนบนเคาน์เตอร์
			draw_rect(Rect2(left + 40 * u, top - 14 * u, 120 * u, 10 * u), Color("f3ead7"))
			draw_circle(Vector2(right - 80 * u, top - 14 * u), 14 * u, Color("d4a843"))
		"kitchen":
			# ถาดขนมปังกับชาร้อน
			_box(Rect2(left + 40 * u, top - 16 * u, 150 * u, 12 * u), Color("c9b38a"), 4 * u)
			_box(Rect2(left + 60 * u, top - 46 * u, 40 * u, 30 * u), Color("ffffff"), 6 * u)
			_box(Rect2(left + 120 * u, top - 36 * u, 50 * u, 20 * u), Color("d9a45a"), 8 * u)
		"call_living":
			# เค้กกับถ้วยชา
			_box(Rect2(left + 24 * u, top - 20 * u, 136 * u, 9 * u), Color("ffffff"), 4 * u)
			_box(Rect2(left + 44 * u, top - 70 * u, 96 * u, 50 * u), Color("8a4a2c"), 6 * u)
			_box(Rect2(left + 44 * u, top - 76 * u, 96 * u, 18 * u), Color("fff1e0"), 8 * u)
			for i in 3:
				draw_circle(Vector2(left + (62 + i * 30) * u, top - 80 * u), 7 * u, Color("d8323c"))
			_box(Rect2(right - 104 * u, top - 52 * u, 54 * u, 38 * u), Color("cfe3ee"), 12 * u)
			draw_arc(Vector2(right - 48 * u, top - 34 * u), 10 * u, -PI / 2, PI / 2, 10, Color("cfe3ee"), 5 * u)
		"call_cafe":
			# กาแฟ มือถือ และรูปของเบน
			_box(Rect2(left + 44 * u, top - 58 * u, 62 * u, 46 * u), Color("ffffff"), 12 * u)
			draw_arc(Vector2(left + 110 * u, top - 38 * u), 12 * u, -PI / 2, PI / 2, 10, Color("ffffff"), 6 * u)
			_box(Rect2(left + 30 * u, top - 16 * u, 94 * u, 7 * u), Color("e9e2d6"), 3 * u)
			_box(Rect2(right - 210 * u, top - 18 * u, 76 * u, 9 * u), Color("23252b"), 4 * u)
			_box(Rect2(right - 100 * u, top - 94 * u, 66 * u, 84 * u), Color("ffffff"), 4 * u)
			_box(Rect2(right - 94 * u, top - 88 * u, 54 * u, 58 * u), Color("a9d4ee"), 2 * u)
			draw_circle(Vector2(right - 67 * u, top - 60 * u), 15 * u, Color("f5cfae"))
			draw_arc(Vector2(right - 67 * u, top - 62 * u), 13 * u, PI, TAU, 14, Color("6a4326"), 8 * u)
			draw_arc(Vector2(right - 67 * u, top - 59 * u), 7 * u, 0.3, PI - 0.3, 8, Color("a8514a"), 2 * u)
		"jack":
			for i in 3:
				_box(Rect2(left + 40 * u + i * 70 * u, top - 50 * u, 44 * u, 46 * u), [Color("ffffff"), Color("f6c445"), Color("5ba4e6")][i], 8 * u)
