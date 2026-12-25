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
	# ----- เรื่องที่ 3: สายโทรศัพท์ปริศนา (kid = สัดส่วนเด็ก) -----
	"helen": {
		"skin": Color("f2cbb0"), "hair": Color("7a4527"), "eye": Color("4f3420"), "lip": Color("c2605f"),
		"top": Color("d9bf97"), "inner": Color("2f8f8b"), "shoulder": 128.0, "head": Vector2(58, 72),
		"style": "bob", "female": true, "outfit": "coat",
	},
	"max": {
		"skin": Color("f5cfae"), "hair": Color("b07a45"), "eye": Color("4b6a3c"), "lip": Color("c47763"),
		"top": Color("d63a3a"), "inner": Color("ffffff"), "shoulder": 98.0, "head": Vector2(70, 74),
		"style": "messy", "female": false, "kid": true, "outfit": "football",
	},
	"lucy": {
		"skin": Color("f9d9c2"), "hair": Color("e8c069"), "eye": Color("3f6c94"), "lip": Color("d9707f"),
		"top": Color("f6cf4a"), "inner": Color("4a78b5"), "shoulder": 92.0, "head": Vector2(68, 73),
		"style": "pigtails", "female": true, "kid": true, "outfit": "dungarees",
	},
	"tom": {
		"skin": Color("eec39b"), "hair": Color("231f24"), "eye": Color("33241c"), "lip": Color("b96b5c"),
		"top": Color("8fc3e6"), "inner": Color("6fa8d0"), "shoulder": 94.0, "head": Vector2(69, 74),
		"style": "bowl", "female": false, "kid": true, "outfit": "hoodie", "glasses": true,
	},
	"ben": {
		"skin": Color("f3c9a8"), "hair": Color("4a2e1e"), "eye": Color("5a3a22"), "lip": Color("c0705f"),
		"top": Color("2b3f66"), "inner": Color("ffffff"), "shoulder": 96.0, "head": Vector2(69, 73),
		"style": "messy", "female": false, "kid": true, "outfit": "stripes",
	},
	"george": {
		"skin": Color("f3c7a8"), "hair": Color("f4f2ec"), "eye": Color("4a6478"), "lip": Color("c4675c"),
		"top": Color("4f7a5a"), "inner": Color("f6ecd6"), "shoulder": 158.0, "head": Vector2(72, 78),
		"style": "grand", "female": false, "fat": true, "cardigan": true,
	},
	"walter": {
		"skin": Color("d9a27c"), "hair": Color("a5a3a0"), "eye": Color("3d5a4a"), "lip": Color("a86550"),
		"top": Color("5f86b8"), "inner": Color("7d5f3c"), "shoulder": 154.0, "head": Vector2(71, 78),
		"style": "fishhat", "female": false, "fat": true, "outfit": "vest",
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


# ชุดของตัวละครเรื่องที่ 3
func _draw_outfit(L: Dictionary, sh: float, top_y: float) -> void:
	var body: Color = L["top"]
	var inner: Color = L["inner"]
	match L["outfit"]:
		"coat":
			_poly([Vector2(-44, top_y - 4), Vector2(-4, top_y + 120), Vector2(-70, top_y + 60)], body.darkened(0.1))
			_poly([Vector2(44, top_y - 4), Vector2(4, top_y + 120), Vector2(70, top_y + 60)], body.darkened(0.1))
			draw_line(Vector2(0, top_y + 110), Vector2(0, 0), body.darkened(0.3), 3.0)
			for i in 3:
				_ell(Vector2(-20, top_y + 140 + i * 40), Vector2(7, 7), Color("6b4a2f"))
		"football":
			# เสื้อบอลเบอร์ 7
			_poly([Vector2(-26, top_y - 14), Vector2(26, top_y - 14), Vector2(0, top_y + 26)], inner)
			for sx in [-1.0, 1.0]:
				_poly([Vector2((sh - 4) * sx, top_y + 60), Vector2((sh - 18) * sx, top_y + 60), Vector2((sh - 20) * sx, 0), Vector2((sh - 6) * sx, 0)], inner)
			_poly([Vector2(-28, top_y + 66), Vector2(30, top_y + 66), Vector2(30, top_y + 82), Vector2(2, top_y + 156), Vector2(-18, top_y + 156), Vector2(8, top_y + 84), Vector2(-28, top_y + 84)], inner)
		"dungarees":
			_poly([Vector2(-50, top_y + 70), Vector2(50, top_y + 70), Vector2(68, 0), Vector2(-68, 0)], inner)
			for sx in [-1.0, 1.0]:
				draw_line(Vector2(42 * sx, top_y + 74), Vector2(52 * sx, top_y - 16), inner, 15.0)
				_ell(Vector2(42 * sx, top_y + 80), Vector2(7, 7), Color("f0c95a"))
			_box_poly(Vector2(0, top_y + 122), Vector2(52, 44), inner.darkened(0.14))
			draw_line(Vector2(-26, top_y + 112), Vector2(26, top_y + 112), Color("f0c95a"), 2.0)
			# ดินสอเสียบกระเป๋า
			draw_line(Vector2(12, top_y + 104), Vector2(16, top_y + 80), Color("e8590c"), 6.0)
		"vest":
			# เชิ้ตลายตาราง + เสื้อกั๊กตกปลา
			for i in 11:
				draw_line(Vector2(-sh + 14 + i * 28, top_y + 24), Vector2(-sh + 14 + i * 28, 0), body.lightened(0.35), 3.0)
			for i in 8:
				draw_line(Vector2(-sh + 6, top_y + 24 + i * 29), Vector2(sh - 6, top_y + 24 + i * 29), body.darkened(0.2), 3.0)
			for sx in [-1.0, 1.0]:
				_poly([Vector2(46 * sx, top_y - 18), Vector2(112 * sx, top_y - 4), Vector2(138 * sx, top_y + 90), Vector2(146 * sx, 0), Vector2(34 * sx, 0), Vector2(26 * sx, top_y + 84)], inner)
				_box_poly(Vector2(82 * sx, top_y + 84), Vector2(56, 42), inner.darkened(0.16))
				_box_poly(Vector2(88 * sx, top_y + 172), Vector2(70, 56), inner.darkened(0.16))
				draw_line(Vector2(54 * sx, top_y + 76), Vector2(110 * sx, top_y + 76), Color("d9c08c"), 3.0)
			_poly([Vector2(-30, top_y - 10), Vector2(0, top_y + 30), Vector2(-34, top_y + 28)], body.lightened(0.2))
			_poly([Vector2(30, top_y - 10), Vector2(0, top_y + 30), Vector2(34, top_y + 28)], body.lightened(0.2))
		"stripes":
			# เสื้อยืดลายเขียวขาว + แจ็กเก็ตเปิด
			_poly([Vector2(-34, top_y - 14), Vector2(34, top_y - 14), Vector2(46, 0), Vector2(-46, 0)], inner)
			for i in 7:
				var y := top_y + 14 + i * 34.0
				_box_poly(Vector2(0, y), Vector2(74 + i * 2.5, 15), Color("4fa06a"))
			for sx in [-1.0, 1.0]:
				_poly([Vector2(26 * sx, top_y - 18), Vector2(54 * sx, top_y - 12), Vector2(42 * sx, top_y + 70), Vector2(44 * sx, 0), Vector2(36 * sx, 0), Vector2(32 * sx, top_y + 70)], body.lightened(0.18))
		"hoodie":
			_ell(Vector2(0, top_y + 4), Vector2(58, 28), inner)
			_ell(Vector2(0, top_y - 2), Vector2(38, 17), inner.darkened(0.25))
			for sx in [-1.0, 1.0]:
				draw_line(Vector2(16 * sx, top_y + 26), Vector2(18 * sx, top_y + 78), Color.WHITE, 4.0)
			_poly([Vector2(-44, top_y + 160), Vector2(44, top_y + 160), Vector2(60, top_y + 226), Vector2(-60, top_y + 226)], inner)
		_:
			pass


func _draw() -> void:
	var L: Dictionary = LOOK[who]
	var kid: bool = L.get("kid", false)
	var s: float = min(size.y / 560.0, size.x / 400.0) * (0.92 if kid else 1.0)
	var breathe := sin(_t * 1.7) * 2.5
	draw_set_transform(Vector2(size.x * 0.5, size.y), 0.0, Vector2(s, s))

	var skin: Color = L["skin"]
	var shade := skin.darkened(0.12)
	var hair: Color = L["hair"]
	var hr: Vector2 = L["head"]
	var sh: float = L["shoulder"]
	var head := Vector2(sin(_t * 0.9) * 2.0, -392.0 + breathe * 0.6)
	if kid:
		head.y += 36.0
	if mood == "lie":
		head.x += sin(_t * 2.3) * 3.0

	# ---------- ผมด้านหลัง ----------
	if L["style"] == "pigtails":
		for sx in [-1.0, 1.0]:
			var sway := sin(_t * 1.4 + sx) * 3.0
			_ell(head + Vector2((hr.x + 24) * sx + sway, 40), Vector2(24, 56), hair)
			_ell(head + Vector2((hr.x + 26) * sx + sway * 1.4, 82), Vector2(15, 28), hair)
			_ell(head + Vector2((hr.x + 10) * sx, -8), Vector2(12, 12), Color("8a4fc0"))
		_ell(head + Vector2(0, -6), hr + Vector2(9, 11), hair)
	elif L["style"] == "bowl":
		_ell(head + Vector2(0, -8), hr + Vector2(9, 10), hair)
	elif L["style"] == "long":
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
		var sleeve: Color = body.darkened(0.08) if L.get("cardigan", false) or L.has("outfit") else L["inner"]
		_ell(Vector2(-sh + 4, top_y + 60), Vector2(42, 64), sleeve)
		_ell(Vector2(sh - 4, top_y + 60), Vector2(42, 64), sleeve)
		if L.get("cardigan", false):
			# เสื้อเชิ้ตลายสก็อตตรงกลาง + คาร์ดิแกนถัก
			_poly([Vector2(-50, top_y - 4), Vector2(50, top_y - 4), Vector2(40, 0), Vector2(-40, 0)], L["inner"])
			for i in (0 if who == "george" else 6):
				draw_line(Vector2(-48 + i * 18, top_y), Vector2(-40 + i * 16, 0), Color("2f6b3a", 0.8), 4.0)
			for i in (0 if who == "george" else 8):
				draw_line(Vector2(-48, top_y + 20 + i * 30), Vector2(48, top_y + 20 + i * 30), Color("2f6b3a", 0.6), 3.0)
			_poly([Vector2(-52, top_y - 4), Vector2(-8, top_y + 60), Vector2(-24, 0), Vector2(-sh - 20, 0), Vector2(-sh, top_y + 40)], body)
			_poly([Vector2(52, top_y - 4), Vector2(8, top_y + 60), Vector2(24, 0), Vector2(sh + 20, 0), Vector2(sh, top_y + 40)], body)
			for i in 5:
				_ell(Vector2(-22, top_y + 90 + i * 34), Vector2(5, 5), Color("d8c09a"))
			# กระเป๋าเสื้อ (ตุงๆ มีกุญแจ)
			_box_poly(Vector2(sh - 70, top_y + 170), Vector2(52, 44), body.darkened(0.18))
		elif L.has("outfit"):
			_draw_outfit(L, sh, top_y)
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
		if L.has("outfit"):
			_draw_outfit(L, sh, top_y)
		elif who == "lina":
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
	if kid:
		neck_w = 19.0
	_poly([head + Vector2(-neck_w, 40), head + Vector2(neck_w, 40), Vector2(neck_w + 4, top_y + 6), Vector2(-neck_w - 4, top_y + 6)], shade)

	if L.get("outfit", "") == "coat":
		# ผ้าพันคอ
		var sc: Color = L["inner"]
		_ell(Vector2(0, top_y + 2), Vector2(52, 24), sc)
		_arc(Vector2(0, top_y - 4), Vector2(44, 16), PI * 0.1, PI * 0.9, sc.darkened(0.2), 3.0)
		_poly([Vector2(12, top_y + 12), Vector2(42, top_y + 8), Vector2(50, top_y + 112), Vector2(20, top_y + 116)], sc.lightened(0.08))
		draw_line(Vector2(19, top_y + 100), Vector2(49, top_y + 96), sc.darkened(0.25), 4.0)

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
	if who == "max":
		for p in [Vector2(-34, 18), Vector2(-26, 24), Vector2(-40, 26), Vector2(34, 18), Vector2(26, 24), Vector2(40, 26)]:
			_ell(head + p, Vector2(2.4, 2.4), Color("c98a5e"), 10)
	if L["female"] or kid:
		_ell(head + Vector2(-30, 26), Vector2(13, 8), Color(1, 0.55, 0.6, 0.28))
		_ell(head + Vector2(30, 26), Vector2(13, 8), Color(1, 0.55, 0.6, 0.28))

	if who == "george":
		# แก้มแดง เครายาวสีขาว
		for sx in [-1.0, 1.0]:
			_ell(head + Vector2(38 * sx, 18), Vector2(15, 10), Color(0.92, 0.42, 0.38, 0.35))
		_poly([head + Vector2(-hr.x - 1, 0), head + Vector2(-hr.x + 14, 18), head + Vector2(-30, 28), head + Vector2(30, 28), head + Vector2(hr.x - 14, 18), head + Vector2(hr.x + 1, 0),
			head + Vector2(hr.x + 2, 50), head + Vector2(58, 100), head + Vector2(34, 146), head + Vector2(0, 176), head + Vector2(-34, 146), head + Vector2(-58, 100), head + Vector2(-hr.x - 2, 50)], hair)
		for i in 5:
			draw_line(head + Vector2(-36 + i * 18, 70), head + Vector2(-20 + i * 10, 140 - absf(i - 2) * 10), hair.darkened(0.1), 3.0)
		_ell(head + Vector2(0, 43), Vector2(25, 13), Color("c98f78"))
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
		"grand":
			# หัวล้านตรงกลาง ผมขาวข้างหู หนวดหนา
			for sx in [-1.0, 1.0]:
				_ell(head + Vector2((hr.x - 1) * sx, -20), Vector2(15, 28), hair)
			for sx in [-1.0, 1.0]:
				_poly([head + Vector2(0, 24), head + Vector2(24 * sx, 22), head + Vector2(48 * sx, 38), head + Vector2(26 * sx, 38), head + Vector2(0, 34)], hair.darkened(0.04))
		"fishhat":
			for sx in [-1.0, 1.0]:
				_ell(head + Vector2((hr.x - 3) * sx, -12), Vector2(8, 22), hair)
			var hat := Color("b9a676")
			_poly([head + Vector2(-hr.x + 4, -46), head + Vector2(-hr.x + 14, -98), head + Vector2(0, -106), head + Vector2(hr.x - 14, -98), head + Vector2(hr.x - 4, -46)], hat)
			_poly([head + Vector2(-hr.x + 3, -60), head + Vector2(hr.x - 3, -60), head + Vector2(hr.x, -46), head + Vector2(-hr.x, -46)], hat.darkened(0.3))
			_ell(head + Vector2(0, -42), Vector2(hr.x + 36, 14), hat.darkened(0.08))
			# แก้มแดง + หนวดหนาสีเทา คางเกลี้ยง
			for sx in [-1.0, 1.0]:
				_ell(head + Vector2(42 * sx, 20), Vector2(14, 10), Color(0.85, 0.36, 0.28, 0.35))
				_poly([head + Vector2(0, 20), head + Vector2(20 * sx, 19), head + Vector2(38 * sx, 30), head + Vector2(44 * sx, 42), head + Vector2(24 * sx, 40), head + Vector2(0, 34)], Color("8f8c88"))
				for k in 3:
					draw_line(head + Vector2((8 + k * 10) * sx, 23 + k * 2), head + Vector2((12 + k * 11) * sx, 35 + k), Color("76736f"), 2.0)
			# เหยื่อปลอมติดหมวก
			_ell(head + Vector2(30, -56), Vector2(9, 5), Color("e0523f"))
			draw_line(head + Vector2(38, -56), head + Vector2(48, -64), Color("f2c14e"), 3.0)
			for sx in [-1.0, 1.0]:
				draw_line(head + Vector2(40 * sx, 6), head + Vector2(48 * sx, 12), shade.darkened(0.12), 2.0)
				draw_line(head + Vector2(40 * sx, 0), head + Vector2(49 * sx, 1), shade.darkened(0.12), 2.0)
		"messy":
			_poly([head + Vector2(-hr.x - 4, 4), head + Vector2(-hr.x - 8, -36), head + Vector2(-hr.x + 4, -58), head + Vector2(-50, -hr.y - 12),
				head + Vector2(-24, -hr.y - 2), head + Vector2(-8, -hr.y - 24), head + Vector2(14, -hr.y - 6), head + Vector2(40, -hr.y - 14),
				head + Vector2(hr.x - 10, -58), head + Vector2(hr.x + 10, -40), head + Vector2(hr.x + 3, 4), head + Vector2(hr.x - 8, -26),
				head + Vector2(36, -38), head + Vector2(22, -28), head + Vector2(4, -42), head + Vector2(-18, -28), head + Vector2(-34, -40), head + Vector2(-hr.x + 9, -24)], hair)
		"pigtails":
			_poly([head + Vector2(-hr.x - 3, 2), head + Vector2(-hr.x + 4, -46), head + Vector2(0, -hr.y - 6), head + Vector2(hr.x - 4, -46),
				head + Vector2(hr.x + 3, 2), head + Vector2(hr.x - 12, -28), head + Vector2(6, -50), head + Vector2(-30, -34), head + Vector2(-hr.x + 9, -20)], hair)
		"bowl":
			_poly([head + Vector2(-hr.x - 6, 12), head + Vector2(-hr.x - 2, -44), head + Vector2(-34, -hr.y - 6), head + Vector2(34, -hr.y - 6),
				head + Vector2(hr.x + 2, -44), head + Vector2(hr.x + 6, 12), head + Vector2(hr.x - 7, 8), head + Vector2(hr.x - 10, -28),
				head + Vector2(-hr.x + 10, -28), head + Vector2(-hr.x + 7, 8)], hair)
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
	if kid:
		bw = 4.5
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
	if kid:
		er = Vector2(13, 12)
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

	if L.get("glasses", false):
		var gc := Color("2d4a7a")
		for sx in [-1.0, 1.0]:
			_arc(head + Vector2(26 * sx, -3), Vector2(20, 19), 0.0, TAU, gc, 4.0, 28)
			draw_line(head + Vector2(46 * sx, -5), head + Vector2((hr.x - 1) * sx, -7), gc, 4.0, true)
		draw_line(head + Vector2(-6, -5), head + Vector2(6, -5), gc, 4.0, true)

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
