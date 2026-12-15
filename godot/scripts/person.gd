extends Control
## วาดตัวละครแบบเวกเตอร์ พร้อมแอนิเมชัน หายใจ กะพริบตา ขยับปาก และสีหน้าตามอารมณ์
## ออกแบบในกรอบ 400 x 560 จุดอ้างอิงอยู่กลางด้านล่าง (y ติดลบขึ้นข้างบน)

var who := "lina"
var mood := "normal"
var talking := false

var _t := 0.0
var _blink := 0.0
var _next_blink := 2.5
var _mouth := 0.0

const LOOK := {
	"lina": {
		"skin": Color("f3cfb3"), "hair": Color("3b2418"), "eye": Color("4a2f1f"), "lip": Color("c9566b"),
		"top": Color("22325a"), "inner": Color("f4ead8"), "shoulder": 128.0, "head": Vector2(58, 74),
		"style": "long", "female": true,
	},
	"cherry": {
		"skin": Color("f7d6bf"), "hair": Color("a8714a"), "eye": Color("5b3a24"), "lip": Color("e0607e"),
		"top": Color("f4a6c1"), "inner": Color("ffffff"), "shoulder": 118.0, "head": Vector2(56, 70),
		"style": "bob", "female": true,
	},
	"steve": {
		"skin": Color("e8b48f"), "hair": Color("5a3b26"), "eye": Color("3c2a1e"), "lip": Color("a85c4c"),
		"top": Color("6b7280"), "inner": Color("a9c7e8"), "shoulder": 182.0, "head": Vector2(76, 80),
		"style": "steve", "female": false,
	},
	"jack": {
		"skin": Color("f1c6a0"), "hair": Color("1d1b1f"), "eye": Color("2c2a33"), "lip": Color("b06a5a"),
		"top": Color("1f2430"), "inner": Color("2b3142"), "shoulder": 120.0, "head": Vector2(60, 78),
		"style": "jack", "female": false,
	},
	# ----- เรื่องที่ 2: บ้านพักริมทะเลสาบ -----
	"martin": {
		"skin": Color("efc2a2"), "hair": Color("cfcac4"), "eye": Color("3c3a3a"), "lip": Color("b0705e"),
		"top": Color("5b3a26"), "inner": Color("b23a3a"), "shoulder": 186.0, "head": Vector2(78, 82),
		"style": "steve", "female": false, "fat": true, "beard": true, "cardigan": true,
	},
	"clara": {
		"skin": Color("eec6a6"), "hair": Color("4a2c1c"), "eye": Color("4a3020"), "lip": Color("c46a6a"),
		"top": Color("ece4d6"), "inner": Color("8e9196"), "shoulder": 122.0, "head": Vector2(57, 72),
		"style": "bun", "female": true, "apron": true,
	},
	"daniel": {
		"skin": Color("f0c4a0"), "hair": Color("5a3a22"), "eye": Color("3b2a20"), "lip": Color("b06a5a"),
		"top": Color("2e3440"), "inner": Color("9aa5b1"), "shoulder": 130.0, "head": Vector2(60, 78),
		"style": "jack", "female": false, "jacket": true, "stubble": true,
	},
}


func set_who(w: String) -> void:
	who = w
	queue_redraw()


func _process(delta: float) -> void:
	_t += delta
	_next_blink -= delta
	if _next_blink <= 0.0:
		_blink = 0.16
		_next_blink = randf_range(2.2, 5.0)
	_blink = max(0.0, _blink - delta)
	var target := 0.0
	if talking:
		target = 0.25 + 0.75 * abs(sin(_t * 13.0) * sin(_t * 5.3 + 1.0))
	_mouth = lerp(_mouth, target, min(1.0, delta * 18.0))
	queue_redraw()


func _ell(c: Vector2, r: Vector2, col: Color, n := 40) -> void:
	var pts := PackedVector2Array()
	for i in n:
		var a := TAU * i / n
		pts.append(c + Vector2(cos(a) * r.x, sin(a) * r.y))
	draw_colored_polygon(pts, col)


func _box_poly(c: Vector2, sz: Vector2, col: Color) -> void:
	_poly([c - sz / 2, c + Vector2(sz.x / 2, -sz.y / 2), c + sz / 2, c + Vector2(-sz.x / 2, sz.y / 2)], col)


func _poly(pts: Array, col: Color) -> void:
	draw_colored_polygon(PackedVector2Array(pts), col)


func _arc(c: Vector2, r: Vector2, a0: float, a1: float, col: Color, w: float, n := 16) -> void:
	var pts := PackedVector2Array()
	for i in n + 1:
		var a: float = lerp(a0, a1, float(i) / n)
		pts.append(c + Vector2(cos(a) * r.x, sin(a) * r.y))
	draw_polyline(pts, col, w, true)


func _draw() -> void:
	var L: Dictionary = LOOK[who]
	var s: float = min(size.y / 560.0, size.x / 400.0)
	var breathe := sin(_t * 1.7) * 2.5
	draw_set_transform(Vector2(size.x * 0.5, size.y), 0.0, Vector2(s, s))

	var skin: Color = L["skin"]
	var shade := skin.darkened(0.12)
	var hair: Color = L["hair"]
	var hr: Vector2 = L["head"]
	var sh: float = L["shoulder"]
	var head := Vector2(sin(_t * 0.9) * 2.0, -392.0 + breathe * 0.6)
	if mood == "lie":
		head.x += sin(_t * 2.3) * 3.0

	# ---------- ผมด้านหลัง ----------
	if L["style"] == "long":
		_poly([head + Vector2(-hr.x - 16, -10), head + Vector2(hr.x + 16, -10), head + Vector2(hr.x + 34, 200),
			head + Vector2(hr.x + 10, 236), head + Vector2(-hr.x - 10, 236), head + Vector2(-hr.x - 34, 200)], hair)
		_ell(head + Vector2(0, -8), hr + Vector2(18, 16), hair)
	elif L["style"] == "bun":
		_ell(head + Vector2(0, -hr.y - 6), Vector2(34, 28), hair)
		_ell(head + Vector2(0, -4), hr + Vector2(10, 10), hair)
	elif L["style"] == "bob":
		_ell(head + Vector2(0, 6), hr + Vector2(16, 24), hair)
		_poly([head + Vector2(-hr.x - 16, 10), head + Vector2(hr.x + 16, 10), head + Vector2(hr.x + 18, 96),
			head + Vector2(-hr.x - 18, 96)], hair)

	# ---------- ลำตัว ----------
	var top_y := -250.0 + breathe
	var body: Color = L["top"]
	if L.get("fat", false) or who == "steve":
		_ell(Vector2(0, top_y + 40), Vector2(sh, 70), body)
		_poly([Vector2(-sh, top_y + 40), Vector2(sh, top_y + 40), Vector2(sh + 26, 0), Vector2(-sh - 26, 0)], body)
		_ell(Vector2(0, top_y + 175), Vector2(sh + 22, 120), body.lightened(0.04))   # พุง
		# แขนเสื้อเชิ้ต
		var sleeve: Color = body.darkened(0.08) if L.get("cardigan", false) else L["inner"]
		_ell(Vector2(-sh + 4, top_y + 60), Vector2(42, 64), sleeve)
		_ell(Vector2(sh - 4, top_y + 60), Vector2(42, 64), sleeve)
		if L.get("cardigan", false):
			# เสื้อเชิ้ตลายสก็อตตรงกลาง + คาร์ดิแกนถัก
			_poly([Vector2(-50, top_y - 4), Vector2(50, top_y - 4), Vector2(40, 0), Vector2(-40, 0)], L["inner"])
			for i in 6:
				draw_line(Vector2(-48 + i * 18, top_y), Vector2(-40 + i * 16, 0), Color("2f6b3a", 0.8), 4.0)
			for i in 8:
				draw_line(Vector2(-48, top_y + 20 + i * 30), Vector2(48, top_y + 20 + i * 30), Color("2f6b3a", 0.6), 3.0)
			_poly([Vector2(-52, top_y - 4), Vector2(-8, top_y + 60), Vector2(-24, 0), Vector2(-sh - 20, 0), Vector2(-sh, top_y + 40)], body)
			_poly([Vector2(52, top_y - 4), Vector2(8, top_y + 60), Vector2(24, 0), Vector2(sh + 20, 0), Vector2(sh, top_y + 40)], body)
			for i in 5:
				_ell(Vector2(-22, top_y + 90 + i * 34), Vector2(5, 5), Color("d8c09a"))
			# กระเป๋าเสื้อ (ตุงๆ มีกุญแจ)
			_box_poly(Vector2(sh - 70, top_y + 170), Vector2(52, 44), body.darkened(0.18))
		else:
			# คอปกเชิ้ต + เนคไท
			_poly([Vector2(-46, top_y - 4), Vector2(46, top_y - 4), Vector2(0, top_y + 70)], L["inner"])
			_poly([Vector2(-9, top_y + 10), Vector2(9, top_y + 10), Vector2(14, top_y + 120), Vector2(0, top_y + 138), Vector2(-14, top_y + 120)], Color("7a2632"))
			# ลายเสื้อกั๊ก
			for i in 5:
				_ell(Vector2(-58 + (i % 2) * 116, top_y + 120 + i * 18), Vector2(4, 4), body.darkened(0.25))
	else:
		_ell(Vector2(0, top_y + 30), Vector2(sh, 56), body)
		_poly([Vector2(-sh, top_y + 30), Vector2(sh, top_y + 30), Vector2(sh - 6, 0), Vector2(-sh + 6, 0)], body)
		if who == "lina":
			_poly([Vector2(-40, top_y - 2), Vector2(40, top_y - 2), Vector2(0, top_y + 120)], L["inner"])
			_poly([Vector2(-40, top_y - 2), Vector2(-6, top_y + 120), Vector2(-56, top_y + 40)], body.lightened(0.12))
			_poly([Vector2(40, top_y - 2), Vector2(6, top_y + 120), Vector2(56, top_y + 40)], body.lightened(0.12))
		elif L.get("apron", false):
			# เสื้อแขนยาวสีอ่อน + ผ้ากันเปื้อนสีเทา
			_poly([Vector2(-40, top_y + 6), Vector2(40, top_y + 6), Vector2(54, 0), Vector2(-54, 0)], L["inner"])
			draw_line(Vector2(-40, top_y + 6), Vector2(-26, top_y - 6), L["inner"].darkened(0.2), 5.0)
			draw_line(Vector2(40, top_y + 6), Vector2(26, top_y - 6), L["inner"].darkened(0.2), 5.0)
			_poly([Vector2(-36, top_y + 140), Vector2(36, top_y + 140), Vector2(36, top_y + 190), Vector2(-36, top_y + 190)], L["inner"].darkened(0.1))
		elif L.get("jacket", false):
			# เสื้อยืดสีเทา + แจ็กเก็ตสีเข้ม ซิปเปิด
			_poly([Vector2(-40, top_y - 4), Vector2(40, top_y - 4), Vector2(34, 0), Vector2(-34, 0)], L["inner"])
			_poly([Vector2(-44, top_y - 8), Vector2(-20, 0), Vector2(-sh + 6, 0), Vector2(-sh, top_y + 30)], body)
			_poly([Vector2(44, top_y - 8), Vector2(20, 0), Vector2(sh - 6, 0), Vector2(sh, top_y + 30)], body)
			draw_line(Vector2(-22, top_y + 10), Vector2(-20, 0), body.lightened(0.3), 3.0)
			draw_line(Vector2(22, top_y + 10), Vector2(20, 0), body.lightened(0.3), 3.0)
		elif who == "cherry":
			_poly([Vector2(-44, top_y - 4), Vector2(44, top_y - 4), Vector2(30, 0), Vector2(-30, 0)], L["inner"])
			for i in 4:
				_ell(Vector2(-38, top_y + 60 + i * 50), Vector2(5, 5), Color("ffffff"))
		else: # jack: เชิ้ตดำเข้ารูป ปลดกระดุมบน
			_poly([Vector2(-34, top_y - 4), Vector2(34, top_y - 4), Vector2(0, top_y + 64)], skin.darkened(0.05))
			draw_line(Vector2(-34, top_y - 4), Vector2(-6, top_y + 70), body.lightened(0.25), 3.0)
			draw_line(Vector2(34, top_y - 4), Vector2(6, top_y + 70), body.lightened(0.25), 3.0)
			draw_line(Vector2(0, top_y + 70), Vector2(0, 0), body.lightened(0.15), 2.0)

	# ---------- คอ ----------
	var neck_w := 30.0 if not L["female"] else 22.0
	if L.get("fat", false) or who == "steve":
		neck_w = 44.0
	_poly([head + Vector2(-neck_w, 40), head + Vector2(neck_w, 40), Vector2(neck_w + 4, top_y + 6), Vector2(-neck_w - 4, top_y + 6)], shade)

	# ---------- หู ----------
	_ell(head + Vector2(-hr.x + 2, 6), Vector2(12, 18), shade)
	_ell(head + Vector2(hr.x - 2, 6), Vector2(12, 18), shade)
	if who == "lina":
		_ell(head + Vector2(-hr.x + 2, 30), Vector2(5, 5), Color("e2b23c"))
		_ell(head + Vector2(hr.x - 2, 30), Vector2(5, 5), Color("e2b23c"))

	# ---------- หน้า ----------
	if L.get("fat", false) or who == "steve":
		_ell(head + Vector2(0, 30), Vector2(hr.x - 6, hr.y - 20), shade)  # เหนียง
	_ell(head, hr, skin)
	if L["female"]:
		_ell(head + Vector2(-30, 26), Vector2(13, 8), Color(1, 0.55, 0.6, 0.28))
		_ell(head + Vector2(30, 26), Vector2(13, 8), Color(1, 0.55, 0.6, 0.28))

	if L.get("stubble", false):
		_ell(head + Vector2(0, 48), Vector2(hr.x - 16, 26), Color(L["hair"], 0.18))
	# ---------- เครา (Steve, Martin) ----------
	if who == "steve" or L.get("beard", false):
		var beard := hair.lightened(0.05)
		if L.get("beard", false):
			# เคราหนาสีเทาขาว ยาวกว่า Steve
			_ell(head + Vector2(0, 74), Vector2(hr.x - 8, 52), beard)
		_poly([head + Vector2(-hr.x + 4, 0), head + Vector2(-hr.x + 14, 46), head + Vector2(-40, 84), head + Vector2(0, 96),
			head + Vector2(40, 84), head + Vector2(hr.x - 14, 46), head + Vector2(hr.x - 4, 0), head + Vector2(hr.x - 20, 36),
			head + Vector2(30, 52), head + Vector2(-30, 52), head + Vector2(-hr.x + 20, 36)], beard)
		_ell(head + Vector2(0, 40), Vector2(34, 12), beard)   # หนวด

	# ---------- ผมด้านหน้า ----------
	match L["style"]:
		"long":
			_poly([head + Vector2(-hr.x - 4, -6), head + Vector2(-hr.x + 6, -54), head + Vector2(-10, -hr.y - 8),
				head + Vector2(hr.x - 2, -52), head + Vector2(hr.x + 6, 10), head + Vector2(hr.x - 10, -30),
				head + Vector2(10, -48), head + Vector2(-hr.x + 18, -36)], hair)
		"bob":
			_poly([head + Vector2(-hr.x - 6, 10), head + Vector2(-hr.x + 2, -50), head + Vector2(0, -hr.y - 10),
				head + Vector2(hr.x - 2, -50), head + Vector2(hr.x + 6, 10), head + Vector2(hr.x - 8, -24),
				head + Vector2(30, -30), head + Vector2(0, -26), head + Vector2(-30, -30), head + Vector2(-hr.x + 8, -24)], hair)
		"bun":
			_poly([head + Vector2(-hr.x - 4, 4), head + Vector2(-hr.x + 4, -46), head + Vector2(0, -hr.y - 6),
				head + Vector2(hr.x - 4, -46), head + Vector2(hr.x + 4, 4), head + Vector2(hr.x - 10, -30),
				head + Vector2(0, -40), head + Vector2(-hr.x + 10, -30)], hair)
		"steve":
			_arc(head + Vector2(0, -6), Vector2(hr.x - 2, hr.y - 4), PI * 1.02, PI * 1.25, hair, 18)
			_arc(head + Vector2(0, -6), Vector2(hr.x - 2, hr.y - 4), PI * 1.75, PI * 1.98, hair, 18)
			_ell(head + Vector2(-hr.x + 8, -10), Vector2(10, 26), hair)
			_ell(head + Vector2(hr.x - 8, -10), Vector2(10, 26), hair)
		"jack":
			_poly([head + Vector2(-hr.x - 2, -4), head + Vector2(-hr.x + 4, -50), head + Vector2(-20, -hr.y - 12),
				head + Vector2(26, -hr.y - 30), head + Vector2(hr.x + 6, -hr.y + 4), head + Vector2(hr.x + 2, -6),
				head + Vector2(hr.x - 8, -34), head + Vector2(0, -44), head + Vector2(-hr.x + 10, -30)], hair)

	# ---------- คิ้ว ----------
	var bw := 4.0 if L["female"] else 7.0
	if L.get("fat", false) or who == "steve":
		bw = 9.0
	var in_y := 0.0   # ปลายคิ้วด้านใน: + ลง (โกรธ) / - ขึ้น (กังวล เศร้า)
	match mood:
		"angry": in_y = 8.0
		"worried", "sad": in_y = -8.0
		"lie": in_y = -3.0
	var by := -26.0
	var lb := by + (-6.0 if mood == "smug" else 0.0)
	draw_line(head + Vector2(-38, lb), head + Vector2(-12, by + in_y), hair.darkened(0.2), bw, true)
	draw_line(head + Vector2(12, by + in_y), head + Vector2(38, by - (8.0 if mood == "smug" else 0.0)), hair.darkened(0.2), bw, true)

	# ---------- ตา ----------
	var look := Vector2.ZERO
	if mood == "lie":
		look = Vector2(5.0 * sign(sin(_t * 0.8)), 1.5)
	var eh := 1.0
	if _blink > 0.0:
		eh = 0.1
	elif mood == "happy":
		eh = 0.55
	var er := Vector2(11, 9) if L["female"] else Vector2(10, 7)
	if who == "cherry":
		er = Vector2(12, 10)
	for sx in [-1.0, 1.0]:
		var ec := head + Vector2(25 * sx, -4)
		if eh < 0.3:
			draw_line(ec - Vector2(er.x, 0), ec + Vector2(er.x, 0), L["eye"], 3.0, true)
		else:
			_ell(ec, Vector2(er.x, er.y * eh), Color.WHITE)
			_ell(ec + look, Vector2(er.y * 0.75, er.y * 0.75 * eh), L["eye"])
			_ell(ec + look + Vector2(-2, -2), Vector2(2.2, 2.2 * eh), Color(1, 1, 1, 0.9))
			if L["female"]:
				_arc(ec, Vector2(er.x + 1, er.y * eh + 1), PI * 1.05, PI * 1.95, Color("2a1a14"), 3.0)
		if L.get("fat", false) or who == "steve":
			_arc(ec + Vector2(14 * sx, 4), Vector2(6, 5), PI * 0.1, PI * 0.5, shade.darkened(0.15), 1.5, 6)

	# ---------- จมูก ----------
	draw_polyline(PackedVector2Array([head + Vector2(-2, 2), head + Vector2(-6, 22), head + Vector2(3, 24)]), shade.darkened(0.15), 2.5, true)

	# ---------- ปาก ----------
	var mc := head + Vector2(0, 58 if (who == "steve" or L.get("fat", false)) else 46)
	var lip: Color = L["lip"]
	if _mouth > 0.05:
		_ell(mc, Vector2(14, 3 + 12 * _mouth), Color("5a1f22"))
		_ell(mc + Vector2(0, 2 + 8 * _mouth), Vector2(8, 3 * _mouth), Color("d77a7a"))
	else:
		match mood:
			"happy":
				_arc(mc + Vector2(0, -8), Vector2(18, 12), PI * 0.15, PI * 0.85, lip, 4.0)
			"sad", "worried":
				_arc(mc + Vector2(0, 10), Vector2(14, 8), PI * 1.15, PI * 1.85, lip, 4.0)
			"angry":
				draw_line(mc + Vector2(-14, 0), mc + Vector2(14, 0), lip, 4.0, true)
			"smug":
				draw_polyline(PackedVector2Array([mc + Vector2(-14, 0), mc + Vector2(4, 2), mc + Vector2(16, -7)]), lip, 4.0, true)
			"lie":
				draw_polyline(PackedVector2Array([mc + Vector2(-12, 2), mc + Vector2(0, -1), mc + Vector2(12, 3)]), lip, 4.0, true)
			_:
				_arc(mc + Vector2(0, -4), Vector2(14, 6), PI * 0.2, PI * 0.8, lip, 4.0)

	# ---------- เหงื่อตอนโกหก ----------
	if mood == "lie":
		var sw := head + Vector2(hr.x - 6, -30 + fmod(_t * 14.0, 30.0))
		_ell(sw, Vector2(5, 8), Color(0.65, 0.85, 1.0, 0.85))

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
