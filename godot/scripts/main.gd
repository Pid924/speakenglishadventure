extends Control
## เกมนักสืบฝึกพูดภาษาอังกฤษ "Who Took the Key?"
## ตัวละครพูด → ผู้เล่นอ่านตัวเลือกที่อยากพูดให้ครบทุกคำ → ไปฉากต่อไป
## ระบบเสียง/ไมค์/วิดีโอ อยู่ใน web/sea.js (เรียกผ่าน JavaScriptBridge)

const LIMIT_START := 15.0
const LIMIT_STEP := 5.0
const LIMIT_MAX := 30.0
const SHOW_TYPE_AFTER := 3

const C_INK := Color("2b2118")
const C_MUTED := Color("7a6a5c")
const C_ACCENT := Color("e8590c")
const C_NAVY := Color("1d2b4f")
const C_OK := Color("2b8a3e")
const C_BAD := Color("c92a2a")

var story := Story.new()
var web := false
var has_sr := false

var font_body: Font
var font_bold: Font
var font_title: Font

# ฉาก
var bg: Control
var person: Control
var mates: Array = []
var finale_dim: ColorRect
var fg: Control
var panel_scroll: ScrollContainer
var panel: VBoxContainer
var bubble: PanelContainer
var name_label: Label
var en_label: RichTextLabel
var th_label: Label
var opts_box: VBoxContainer
var mic_row: HBoxContainer
var mic_panel: PanelContainer
var mic_btn: Button
var mic_bar: ProgressBar
var hint_label: Label
var heard_label: Label
var type_row: HBoxContainer
var type_input: LineEdit
var type_show_btn: Button
var top_bar: PanelContainer
var notebook_btn: Button
var thai_btn: Button
var fade: ColorRect
var fade_label: Label
var toast: PanelContainer
var toast_label: Label
var overlay_layer: Control
var title_screen: Control
var portrait := false

# สถานะ
var cur_id := ""
var cur_speaker := ""
var cur_opts: Array = []
var cards: Array = []
var phase := "title"      # title / speaking / choose / listening / busy
var fails := 0
var silent := 0
var limit := 15.0
var speak_wait := 0.0
var clip_on := false
var show_th := true
var slow := false
var last_marks = null
var stats := {"lines": 0, "tries": 0, "retries": 0}
var _layout_busy := false
var _layout_queued := false
# มือถือ (จอแนวตั้ง): ซ่อนคำพูดและคำแปลไว้ กดปุ่มเพื่อดู
var mob_bar: HBoxContainer
var mob_name: Label
var line_btn: Button
var tr_btn: Button
var bubble_head: HBoxContainer
var mob_line := false
var mob_tr := false


# ======================= เริ่มต้น =======================
func _ready() -> void:
	web = OS.has_feature("web")
	_set_tab_title.call_deferred()   # อย่าเปลี่ยน config/name แทน เพราะการตั้งค่าของผู้เล่นเก็บตามชื่อนั้น
	if web:
		has_sr = bool(_js("SEA.hasSR()"))
	cur_story = STORIES[0]
	story.load_story(cur_story["file"])
	font_body = load("res://fonts/Sarabun-Regular.ttf")
	font_bold = load("res://fonts/Sarabun-Bold.ttf")
	font_title = load("res://fonts/Kanit-Bold.ttf")
	theme = _make_theme()
	_load_i18n()
	_load_settings()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_game()
	_build_title()
	get_viewport().size_changed.connect(_on_resize)
	mic_panel.minimum_size_changed.connect(_queue_layout)
	panel.minimum_size_changed.connect(_queue_layout)
	bubble.minimum_size_changed.connect(_queue_layout)
	_on_resize()
	_probe_clips()


# เช็กว่ามีคลิปไหนบ้าง ทุกเรื่องตั้งแต่เปิดเกม จะได้พร้อมก่อนกดเริ่ม
func _probe_clips() -> void:
	if not web:
		return
	var ids: Array = []
	for s in STORIES:
		var f := FileAccess.open(s["file"], FileAccess.READ)
		if f == null:
			continue
		var d = JSON.parse_string(f.get_as_text())
		if d is Dictionary:
			for id in d["nodes"]:
				ids.append(id)
				if d["nodes"][id].has("finale"):
					ids.append(d["nodes"][id]["finale"])
	_js("SEA.probe(%s)" % JSON.stringify(JSON.stringify(ids)))


func _js(code: String):
	if not web:
		return null
	return JavaScriptBridge.eval(code, true)


func _q(s: String) -> String:
	return JSON.stringify(s)


func _make_theme() -> Theme:
	var t := Theme.new()
	t.default_font = font_body
	t.default_font_size = 26
	t.set_color("font_color", "Label", C_INK)
	var btn := StyleBoxFlat.new()
	btn.bg_color = C_ACCENT
	btn.set_corner_radius_all(40)
	btn.content_margin_left = 26
	btn.content_margin_right = 26
	btn.content_margin_top = 10
	btn.content_margin_bottom = 12
	btn.shadow_color = Color(0, 0, 0, 0.18)
	btn.shadow_size = 6
	btn.shadow_offset = Vector2(0, 3)
	var hov := btn.duplicate()
	hov.bg_color = C_ACCENT.lightened(0.12)
	var prs := btn.duplicate()
	prs.bg_color = C_ACCENT.darkened(0.15)
	var dis := btn.duplicate()
	dis.bg_color = Color("c9bfb5")
	t.set_stylebox("normal", "Button", btn)
	t.set_stylebox("hover", "Button", hov)
	t.set_stylebox("pressed", "Button", prs)
	t.set_stylebox("disabled", "Button", dis)
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_color("font_color", "Button", Color.WHITE)
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_color("font_pressed_color", "Button", Color.WHITE)
	t.set_font("font", "Button", font_bold)
	var le := StyleBoxFlat.new()
	le.bg_color = Color.WHITE
	le.set_corner_radius_all(16)
	le.border_color = Color("e0d4c8")
	le.set_border_width_all(2)
	le.content_margin_left = 16
	le.content_margin_right = 16
	le.content_margin_top = 8
	le.content_margin_bottom = 8
	t.set_stylebox("normal", "LineEdit", le)
	t.set_stylebox("focus", "LineEdit", le)
	t.set_color("font_color", "LineEdit", C_INK)
	t.set_color("font_color", "CheckBox", C_INK)
	t.set_color("font_hover_color", "CheckBox", C_INK)
	t.set_color("font_pressed_color", "CheckBox", C_INK)
	t.set_color("font_hover_pressed_color", "CheckBox", C_INK)
	t.set_stylebox("normal", "CheckBox", StyleBoxEmpty.new())
	t.set_stylebox("hover", "CheckBox", StyleBoxEmpty.new())
	t.set_stylebox("pressed", "CheckBox", StyleBoxEmpty.new())
	t.set_stylebox("hover_pressed", "CheckBox", StyleBoxEmpty.new())
	t.set_stylebox("focus", "CheckBox", StyleBoxEmpty.new())
	var bar_bg := StyleBoxFlat.new()
	bar_bg.bg_color = Color("eadfd3")
	bar_bg.set_corner_radius_all(8)
	var bar_fg := StyleBoxFlat.new()
	bar_fg.bg_color = C_ACCENT
	bar_fg.set_corner_radius_all(8)
	t.set_stylebox("background", "ProgressBar", bar_bg)
	t.set_stylebox("fill", "ProgressBar", bar_fg)
	return t


func _panel_style(col: Color, radius := 24, shadow := true) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 22
	sb.content_margin_right = 22
	sb.content_margin_top = 16
	sb.content_margin_bottom = 16
	if shadow:
		sb.shadow_color = Color(0, 0, 0, 0.22)
		sb.shadow_size = 14
		sb.shadow_offset = Vector2(0, 5)
	return sb


func _label(text: String, size := 26, col := C_INK, f: Font = null) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	if f:
		l.add_theme_font_override("font", f)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _button(text: String, cb: Callable, col := C_ACCENT, size := 26) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", size)
	if col != C_ACCENT:
		for st in ["normal", "hover", "pressed"]:
			var sb: StyleBoxFlat = theme.get_stylebox(st, "Button").duplicate()
			sb.bg_color = col if st == "normal" else (col.lightened(0.1) if st == "hover" else col.darkened(0.15))
			b.add_theme_stylebox_override(st, sb)
	b.pressed.connect(cb)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	return b


# ======================= สร้างหน้าจอ =======================
func _build_game() -> void:
	bg = Control.new()
	bg.set_script(load("res://scripts/office_bg.gd"))
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	person = Control.new()
	person.set_script(load("res://scripts/person.gd"))
	person.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(person)
	fg = Control.new()
	fg.set_script(load("res://scripts/office_bg.gd"))
	fg.front = true
	fg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fg)

	# แถบด้านบน
	top_bar = PanelContainer.new()
	var tsb := _panel_style(Color(C_NAVY, 0.92), 0, false)
	tsb.content_margin_top = 8
	tsb.content_margin_bottom = 8
	top_bar.add_theme_stylebox_override("panel", tsb)
	add_child(top_bar)
	var th := HBoxContainer.new()
	th.add_theme_constant_override("separation", 14)
	top_bar.add_child(th)
	var tl := _label("Who Took the Key?", 30, Color("ffd43b"), font_title)
	tl.name = "TopTitle"
	tl.autowrap_mode = TextServer.AUTOWRAP_OFF
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	th.add_child(tl)
	thai_btn = _button(T("แปลไทย: เปิด"), _toggle_thai, Color("3b4a75"), 22)
	th.add_child(thai_btn)
	notebook_btn = _button(T("สมุดเบาะแส 0"), _open_notebook, Color("2f9e44"), 22)
	th.add_child(notebook_btn)

	# แผงบทสนทนา
	panel_scroll = ScrollContainer.new()
	panel_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(panel_scroll)
	panel = VBoxContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_constant_override("separation", 8)
	panel_scroll.add_child(panel)

	bubble = PanelContainer.new()
	bubble.add_theme_stylebox_override("panel", _panel_style(Color("fffdf8")))
	panel.add_child(bubble)
	var bv := VBoxContainer.new()
	bv.add_theme_constant_override("separation", 6)
	bubble.add_child(bv)
	var nh := HBoxContainer.new()
	bubble_head = nh
	bv.add_child(nh)
	name_label = _label("", 24, C_ACCENT, font_bold)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nh.add_child(name_label)
	nh.add_child(_button(T("ฟังอีกครั้ง"), _replay, Color("8c7b6b"), 20))
	en_label = RichTextLabel.new()
	en_label.bbcode_enabled = true
	en_label.fit_content = true
	en_label.scroll_active = false
	en_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	en_label.add_theme_font_override("normal_font", font_bold)
	en_label.add_theme_font_size_override("normal_font_size", 27)
	en_label.add_theme_color_override("default_color", C_INK)
	bv.add_child(en_label)
	th_label = _label("", 20, C_MUTED)
	bv.add_child(th_label)

	var ol := _label(T("พูดตอบ (อ่านให้ครบทุกคำ):"), 22, Color.WHITE, font_bold)
	ol.name = "AnswerLabel"
	ol.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.55))
	ol.add_theme_constant_override("outline_size", 6)
	panel.add_child(ol)
	opts_box = VBoxContainer.new()
	opts_box.add_theme_constant_override("separation", 8)
	panel.add_child(opts_box)

	# แถบไมค์
	mic_panel = PanelContainer.new()
	mic_panel.add_theme_stylebox_override("panel", _panel_style(Color("fffdf8"), 24))
	add_child(mic_panel)
	var mv := VBoxContainer.new()
	mv.add_theme_constant_override("separation", 8)
	mic_panel.add_child(mv)
	mic_row = HBoxContainer.new()
	mic_row.add_theme_constant_override("separation", 14)
	mv.add_child(mic_row)
	mic_btn = _button(T("เริ่มพูด"), _on_mic, C_ACCENT, 26)
	mic_btn.custom_minimum_size = Vector2(170, 64)
	mic_row.add_child(mic_btn)
	var mvv := VBoxContainer.new()
	mvv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mic_row.add_child(mvv)
	hint_label = _label("", 22, C_MUTED)
	mvv.add_child(hint_label)
	mic_bar = ProgressBar.new()
	mic_bar.show_percentage = false
	mic_bar.custom_minimum_size = Vector2(0, 12)
	mic_bar.max_value = 1.0
	mic_bar.value = 0.0
	mvv.add_child(mic_bar)
	heard_label = _label("", 22, C_INK)
	mv.add_child(heard_label)
	type_show_btn = _button(T("พิมพ์แทน"), _show_typing, Color("8c7b6b"), 20)
	type_show_btn.visible = false
	type_show_btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	mv.add_child(type_show_btn)
	type_row = HBoxContainer.new()
	type_row.visible = false
	mv.add_child(type_row)
	type_input = LineEdit.new()
	type_input.placeholder_text = T("พิมพ์ประโยคที่อยากตอบ")
	type_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	type_input.text_submitted.connect(func(_t): _submit_typed())
	type_input.keep_editing_on_text_submit = true
	type_row.add_child(type_input)
	type_row.add_child(_button(T("ส่ง"), _submit_typed, C_NAVY, 22))

	# แถบปุ่มบนมือถือ: ชื่อตัวละคร · ดูคำพูด · ดูคำแปล · ฟังอีกครั้ง
	mob_bar = HBoxContainer.new()
	mob_bar.add_theme_constant_override("separation", 8)
	mob_bar.visible = false
	add_child(mob_bar)
	var np := PanelContainer.new()
	var nps := _panel_style(Color(1, 1, 1, 0.92), 18, false)
	nps.content_margin_top = 4
	nps.content_margin_bottom = 4
	nps.content_margin_left = 14
	nps.content_margin_right = 14
	np.add_theme_stylebox_override("panel", nps)
	np.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	np.custom_minimum_size = Vector2(76, 0)
	mob_bar.add_child(np)
	mob_name = _label("", 22, C_ACCENT, font_bold)
	mob_name.autowrap_mode = TextServer.AUTOWRAP_OFF
	mob_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	mob_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	np.add_child(mob_name)
	line_btn = _button(T("ดูคำพูด"), func():
		mob_line = not mob_line
		_update_thai(), C_NAVY, 20)
	mob_bar.add_child(line_btn)
	tr_btn = _button(T("ดูคำแปล"), func():
		mob_tr = not mob_tr
		_update_thai(), Color("3b4a75"), 20)
	mob_bar.add_child(tr_btn)
	mob_bar.add_child(_button(T("ฟังอีกครั้ง"), _replay, Color("8c7b6b"), 20))

	# ตัวแจ้งเบาะแสใหม่
	toast = PanelContainer.new()
	toast.add_theme_stylebox_override("panel", _panel_style(Color("2f9e44"), 20))
	toast_label = _label("", 22, Color.WHITE, font_bold)
	toast.add_child(toast_label)
	toast.modulate.a = 0.0
	toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(toast)

	fade = ColorRect.new()
	fade.color = Color(0.07, 0.09, 0.16, 1.0)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade.modulate.a = 0.0
	add_child(fade)
	fade_label = _label("", 40, Color.WHITE, font_title)
	fade_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fade_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	fade_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.add_child(fade_label)

	overlay_layer = Control.new()
	overlay_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(overlay_layer)


const STORIES := [
	{"id": "key", "title": "Who Took the Key?", "th": "กุญแจตู้เอกสารหาย", "file": "res://story.json", "icon": "key",
		"sub": "เกมนักสืบ ฝึกพูดภาษาอังกฤษ", "end": "Jack คืนกุญแจและเงินสดให้ Lina แล้ว คุณคือนักสืบตัวจริง!",
		"desc": "กุญแจตู้เอกสารของ Lina หายไป! เธอสงสัย Steve, Cherry และ Jack ลองคุยกับทุกคน เก็บเบาะแส และจับให้ได้ว่าใครโกหก เพราะทุกคนอาจไม่ได้พูดความจริง",
		"tag": "เกมนักสืบ · ออฟฟิศ · 4 ตัวละคร"},
	{"id": "lily", "title": "The Night Lily Vanished", "th": "คืนที่ลิลลี่หายตัวไป", "file": "res://lily.json", "icon": "lily",
		"sub": "เกมตามหาคนหาย ฝึกพูดภาษาอังกฤษ", "end": "",
		"desc": "ลิลลี่ นักศึกษาวัย 22 หายตัวไปจากบ้านพักริมทะเลสาบตอนเช้า ทั้งที่กระเป๋ากับมือถือยังอยู่ในห้อง คุยกับลุงมาร์ติน คลาร่า และแดเนียล เก็บเบาะแส แล้วตัดสินใจว่าจะปิดคดีแบบไหน",
		"tag": "ตามหาคนหาย · บ้านพักริมทะเลสาบ · 3 ฉากจบ"},
	{"id": "call", "title": "The Strange Phone Call", "th": "สายโทรศัพท์ปริศนา", "file": "res://call.json", "icon": "phone",
		"sub": "เกมสืบคดีเด็กหาย ฝึกพูดภาษาอังกฤษ", "end": "",
		"desc": "เบนถูกลักพาตัว แต่คนร้ายไม่เรียกร้องอะไร และพ่อแม่ก็ไม่ยอมแจ้งความ ป้า Helen ขอให้คุณช่วยสืบ วานเพื่อนสามคนของเบนไปหาเบาะแสในบ้าน แล้วหาให้เจอว่าใครอยู่เบื้องหลัง",
		"tag": "สืบคดี · ครอบครัวและเพื่อน · 5 ฉากจบ"},
]
var cur_story: Dictionary = {}
const MISS_CHOICES := [["อัตโนมัติ", -1], ["0 คำ", 0], ["1 คำ", 1], ["2 คำ", 2], ["3 คำ", 3]]
const TIME_CHOICES := [["10 วิ", 10], ["15 วิ", 15], ["20 วิ", 20], ["30 วิ", 30], ["45 วิ", 45], ["60 วิ", 60]]
const SETTINGS_PATH := "user://settings.cfg"
const LANGS := [["ไทย", "th"], ["English", "en"], ["Deutsch", "de"], ["Nederlands", "nl"]]

## ภาษาเมนู/คำแปล (ตัวละครยังพูดอังกฤษ) ข้อความไทยในโค้ดและ story.json เป็นคีย์ คำแปลอยู่ใน i18n.json
var lang := ""
var i18n := {}


func T(s: String) -> String:
	if lang == "th" or lang == "":
		return s
	var e = i18n.get(s)
	if e is Dictionary and e.has(lang):
		return e[lang]
	return s


func _load_i18n() -> void:
	var f := FileAccess.open("res://i18n.json", FileAccess.READ)
	if f:
		var d = JSON.parse_string(f.get_as_text())
		if d is Dictionary:
			i18n = d
## เปลี่ยนเลขนี้ทุกครั้งที่อัปเดตเกม
const VERSION := "v1.9.5 · 2026-12-26"

var menu_card: PanelContainer
var story_card: PanelContainer
var miss_allow := -1
var limit_start := 15.0
var miss_hint: Label


func _load_settings() -> void:
	if lang == "":
		var bl := str(_js("SEA.lang()")) if web else "th"
		lang = "th"
		for l in ["th", "en", "de", "nl"]:
			if bl.begins_with(l):
				lang = l
	var cf := ConfigFile.new()
	if cf.load(SETTINGS_PATH) != OK:
		return
	show_th = bool(cf.get_value("s", "show_th", show_th))
	slow = bool(cf.get_value("s", "slow", slow))
	miss_allow = int(cf.get_value("s", "miss", miss_allow))
	limit_start = float(cf.get_value("s", "time", limit_start))
	lang = str(cf.get_value("s", "lang", lang))


func _save_settings() -> void:
	var cf := ConfigFile.new()
	cf.set_value("s", "show_th", show_th)
	cf.set_value("s", "slow", slow)
	cf.set_value("s", "miss", miss_allow)
	cf.set_value("s", "time", limit_start)
	cf.set_value("s", "lang", lang)
	cf.save(SETTINGS_PATH)
	_apply_miss()


func _apply_miss() -> void:
	_js("SEA.setMiss(%d)" % miss_allow)


func _limit_max() -> float:
	return max(LIMIT_MAX, limit_start + 15.0)


func _title_card(nm: String) -> PanelContainer:
	var card := PanelContainer.new()
	card.name = nm
	var csb := _panel_style(Color("fffaf3"), 32)
	csb.content_margin_left = 36
	csb.content_margin_right = 36
	csb.content_margin_top = 24
	csb.content_margin_bottom = 28
	card.add_theme_stylebox_override("panel", csb)
	return card


func _seg_style(col: Color, border: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(30)
	sb.set_border_width_all(2)
	sb.border_color = border
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	return sb


# แถวปุ่มเลือก (กดได้ทีละอัน)
func _seg(choices: Array, current, cb: Callable) -> HFlowContainer:
	var row := HFlowContainer.new()
	row.add_theme_constant_override("h_separation", 8)
	row.add_theme_constant_override("v_separation", 8)
	var group := ButtonGroup.new()
	var off := _seg_style(Color("f3ebe0"), Color("e2d5c3"))
	var on := _seg_style(C_NAVY, C_NAVY)
	for ch in choices:
		var b := Button.new()
		b.text = T(ch[0])
		b.toggle_mode = true
		b.button_group = group
		b.add_theme_font_size_override("font_size", 21)
		for st in ["normal", "hover", "focus", "disabled"]:
			b.add_theme_stylebox_override(st, off)
		for st in ["pressed", "hover_pressed"]:
			b.add_theme_stylebox_override(st, on)
		b.add_theme_color_override("font_color", C_INK)
		b.add_theme_color_override("font_hover_color", C_INK)
		b.add_theme_color_override("font_focus_color", C_INK)
		b.add_theme_color_override("font_pressed_color", Color.WHITE)
		b.add_theme_color_override("font_hover_pressed_color", Color.WHITE)
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		b.button_pressed = ch[1] == current
		var val = ch[1]
		b.toggled.connect(func(pressed): if pressed: cb.call(val))
		row.add_child(b)
	return row


func _set_miss(v) -> void:
	miss_allow = int(v)
	_update_miss_hint()
	_save_settings()


func _set_lang(v) -> void:
	if str(v) == lang:
		return
	lang = str(v)
	_save_settings()
	if web:
		_js("SEA.stopClip()")
		_js("SEA.stopSpeak()")
	get_tree().call_deferred("reload_current_scene")


func _set_time(v) -> void:
	limit_start = float(v)
	_save_settings()


func _update_miss_hint() -> void:
	if miss_hint == null:
		return
	if miss_allow < 0:
		miss_hint.text = T("อัตโนมัติ: ประโยคสั้นต้องพูดครบ ยาว 10 คำขึ้นไปพลาดได้ 1 คำ ทุก 10 คำ")
	elif miss_allow == 0:
		miss_hint.text = T("ต้องพูดครบทุกคำ")
	else:
		miss_hint.text = T("พูดผิดหรือขาดได้ไม่เกิน %d คำ (ประโยคสั้นมากต้องพูดได้อย่างน้อยครึ่งหนึ่ง)") % miss_allow


func _build_title() -> void:
	_apply_miss()
	title_screen = ColorRect.new()
	title_screen.color = Color(0.07, 0.09, 0.16, 0.86)
	title_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(title_screen)
	var sc := ScrollContainer.new()
	sc.set_anchors_preset(Control.PRESET_FULL_RECT)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	title_screen.add_child(sc)
	var cc := CenterContainer.new()
	cc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.add_child(cc)
	var holder := VBoxContainer.new()
	cc.add_child(holder)
	menu_card = _title_card("Card")
	holder.add_child(menu_card)
	story_card = _title_card("StoryCard")
	story_card.visible = false
	holder.add_child(story_card)

	# ---------- เมนูรวม ----------
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	menu_card.add_child(v)
	var t := _label("Speak English Adventure", 40, C_NAVY, font_title)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var st := _label(T("ฝึกพูดภาษาอังกฤษผ่านเรื่องราว เลือกเรื่องที่อยากเล่นได้เลย"), 21, C_MUTED)
	st.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(st)
	var lr := _seg(LANGS, lang, _set_lang)
	lr.alignment = FlowContainer.ALIGNMENT_CENTER
	v.add_child(lr)
	v.add_child(_label(T("เลือกเรื่อง"), 24, C_ACCENT, font_bold))
	for s in STORIES:
		v.add_child(_story_tile(s))
	var soon := PanelContainer.new()
	var ssb := _seg_style(Color("f6f1ea"), Color("e2d5c3"))
	ssb.set_corner_radius_all(20)
	ssb.content_margin_left = 20
	ssb.content_margin_top = 10
	ssb.content_margin_bottom = 10
	soon.add_theme_stylebox_override("panel", ssb)
	soon.add_child(_label(T("เรื่องใหม่ เร็ว ๆ นี้..."), 20, C_MUTED))
	v.add_child(soon)
	if web and not has_sr:
		v.add_child(_label(T("เบราว์เซอร์นี้ฟังเสียงไม่ได้ แนะนำ Chrome, Edge หรือ Safari (หรือพิมพ์คำตอบแทน)"), 19, C_BAD, font_bold))

	var sep := HSeparator.new()
	sep.add_theme_constant_override("separation", 10)
	v.add_child(sep)
	v.add_child(_label(T("ตั้งค่า"), 24, C_ACCENT, font_bold))
	if lang != "th":
		v.add_child(_label("The characters speak English. Menus, hints and translations use the language above." if lang == "en" else T("ตัวละครพูดภาษาอังกฤษ ส่วนเมนู คำใบ้ และคำแปลใช้ภาษาที่เลือกด้านบน"), 18, C_MUTED))
	v.add_child(_label(T("พูดผิดหรือขาดได้กี่คำ ถึงยังให้ผ่าน"), 21, C_INK, font_bold))
	v.add_child(_seg(MISS_CHOICES, miss_allow, _set_miss))
	miss_hint = _label("", 18, C_MUTED)
	v.add_child(miss_hint)
	_update_miss_hint()
	v.add_child(_label(T("เวลาพูดแต่ละรอบ"), 21, C_INK, font_bold))
	v.add_child(_seg(TIME_CHOICES, int(limit_start), _set_time))
	v.add_child(_label(T("ถ้าพูดไม่ทัน รอบถัดไปจะได้เวลาเพิ่มอีกรอบละ 5 วินาที"), 18, C_MUTED))
	var row := HFlowContainer.new()
	row.add_theme_constant_override("h_separation", 24)
	v.add_child(row)
	var cb1 := CheckBox.new()
	cb1.text = T("แสดงคำแปลไทย")
	cb1.button_pressed = show_th
	cb1.add_theme_font_size_override("font_size", 21)
	cb1.toggled.connect(func(on): show_th = on; _update_thai(); _save_settings())
	cb1.visible = lang != "en"
	row.add_child(cb1)
	var cb2 := CheckBox.new()
	cb2.text = T("ตัวละครพูดช้าลง")
	cb2.button_pressed = slow
	cb2.add_theme_font_size_override("font_size", 21)
	cb2.toggled.connect(func(on): slow = on; _save_settings())
	row.add_child(cb2)
	if web:
		var pl := _button(T("คำสั่งสร้างวิดีโอตัวละคร (prompt.html)"), func(): _js("SEA.openPage('prompt.html')"), Color("8c7b6b"), 17)
		pl.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		v.add_child(pl)
	var ver := _label(T("เวอร์ชัน ") + VERSION, 16, C_MUTED)
	ver.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(ver)
	_update_thai()


func _story_tile(s: Dictionary) -> Button:
	var b := Button.new()
	var n := _seg_style(Color("fff3e6"), C_ACCENT)
	n.set_corner_radius_all(22)
	n.content_margin_left = 18
	n.content_margin_right = 18
	n.content_margin_top = 12
	n.content_margin_bottom = 12
	var h := n.duplicate()
	h.bg_color = Color("ffe8d1")
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("focus", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", h)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 14)
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.set_anchors_preset(Control.PRESET_FULL_RECT)
	hb.offset_left = 16
	hb.offset_right = -16
	b.add_child(hb)
	var key := Control.new()
	key.set_script(load("res://scripts/key_icon.gd"))
	key.kind = s["icon"]
	key.custom_minimum_size = Vector2(70, 70)
	key.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(key)
	var tv := VBoxContainer.new()
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tv.alignment = BoxContainer.ALIGNMENT_CENTER
	tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tv.add_theme_constant_override("separation", 0)
	hb.add_child(tv)
	tv.add_child(_label(s["title"], 28, C_NAVY, font_title))
	tv.add_child(_label(T(s["th"]) + "  ·  " + T(s["tag"]), 18, C_MUTED))
	for c in tv.get_children():
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var go := _label(T("เล่น ›"), 24, C_ACCENT, font_bold)
	go.autowrap_mode = TextServer.AUTOWRAP_OFF
	go.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	go.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(go)
	hb.minimum_size_changed.connect(func(): b.custom_minimum_size.y = hb.get_combined_minimum_size().y + 8)
	b.custom_minimum_size.y = 96
	b.pressed.connect(_open_story.bind(s))
	return b


func _open_story(s: Dictionary) -> void:
	_set_tab_title(s["title"])
	for c in story_card.get_children():
		story_card.remove_child(c)
		c.queue_free()
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	story_card.add_child(v)
	if s["id"] != cur_story.get("id", ""):
		cur_story = s
		story.load_story(s["file"])
	var key := Control.new()
	key.set_script(load("res://scripts/key_icon.gd"))
	key.kind = s["icon"]
	key.custom_minimum_size = Vector2(0, 80)
	v.add_child(key)
	var t := _label(s["title"], 50, C_NAVY, font_title)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var st := _label(T(s["sub"]), 26, C_ACCENT, font_bold)
	st.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(st)
	v.add_child(_label(T(s["desc"]), 22, C_INK))
	var go := _button(T("เริ่มสืบสวน"), _start_game, C_ACCENT, 30)
	go.custom_minimum_size = Vector2(0, 68)
	v.add_child(go)
	var mt := T("ตั้งค่า: พลาดได้ %s · เวลาพูด %d วินาที · คำแปลไทย %s") % [
		T("อัตโนมัติ") if miss_allow < 0 else T("%d คำ") % miss_allow, int(limit_start), T("เปิด") if (show_th and lang != "en") else T("ปิด")]
	var ml := _label(mt, 18, C_MUTED, font_bold)
	ml.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(ml)
	v.add_child(_label(T("วิธีเล่น: ตัวละครพูดภาษาอังกฤษ แล้วกด \"เริ่มพูด\" ทุกครั้งก่อนพูด อ่านประโยคที่อยากตอบให้ครบทุกคำ พูดครบแล้วไปต่อเอง · แตะการ์ดคำตอบเพื่อฟังวิธีออกเสียงได้ · เปิด \"สมุดเบาะแส\" ดูสิ่งที่รู้มาแล้ว"), 19, C_MUTED))
	var back := _button(T("‹ กลับเมนู"), _show_menu, Color("8c7b6b"), 20)
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(back)
	menu_card.visible = false
	story_card.visible = true
	_queue_layout()


# ชื่อบนแท็บเบราว์เซอร์: หน้าเลือกเรื่อง = ชื่อเกม, เลือกเรื่องแล้ว = ชื่อเรื่อง
func _set_tab_title(story_title := "") -> void:
	get_window().title = "Speak English Adventure" if story_title == "" else story_title + " · Speak English Adventure"


func _show_menu() -> void:
	_set_tab_title()
	story_card.visible = false
	menu_card.visible = true
	_queue_layout()


# ======================= จัดวาง =======================
func _on_resize() -> void:
	if _layout_busy:
		return
	_layout_busy = true
	var win := get_window()
	var ws := Vector2(win.size)
	var want := Vector2i(600, 1000) if ws.y > ws.x * 1.05 else Vector2i(1280, 720)
	if win.content_scale_size != want:
		win.content_scale_size = want
	_layout_busy = false
	_queue_layout()


func _layout() -> void:
	_layout_queued = false
	var vs := get_viewport_rect().size
	size = vs
	var was_portrait := portrait
	portrait = vs.y > vs.x * 1.05
	var bar_h := 64.0
	var tt := top_bar.find_child("TopTitle", true, false)
	if tt:
		tt.text = cur_story.get("title", "") if not portrait else ""
	top_bar.position = Vector2.ZERO
	top_bar.size = Vector2(vs.x, bar_h)
	var pr: Rect2
	if portrait:
		# มือถือ: ตัวละคร + ช้อย + ไมค์ อยู่ในจอเดียว ไม่ต้องเลื่อน
		if bubble.get_parent() != self:
			bubble.reparent(self)
			move_child(bubble, mob_bar.get_index())
		bubble_head.visible = false
		mob_bar.visible = true
		var m := vs.x * 0.03
		var w := vs.x - 2 * m
		mic_panel.size = Vector2(w, 0)
		var mh := mic_panel.get_combined_minimum_size().y
		mic_panel.size = Vector2(w, mh)
		mic_panel.position = Vector2(m, vs.y - mh - m)
		panel.custom_minimum_size = Vector2(w - 4, 0)
		var ph: float = min(panel.get_combined_minimum_size().y, vs.y * 0.55)
		panel_scroll.position = Vector2(m, mic_panel.position.y - ph - 8)
		panel_scroll.size = Vector2(w, ph)
		_fit_mob_bar(w)
		var mbh := mob_bar.get_combined_minimum_size().y
		mob_bar.position = Vector2(m, bar_h + 6)
		mob_bar.size = Vector2(w, mbh)
		var top := bar_h + 6 + mbh + 4
		pr = Rect2(vs.x * 0.08, top, vs.x * 0.84, max(120.0, panel_scroll.position.y - 6 - top))
		bubble.size = Vector2(w, 0)
		var bh := bubble.get_combined_minimum_size().y
		bubble.size = Vector2(w, bh)
		bubble.position = Vector2(m, max(top, panel_scroll.position.y - bh - 10))
	else:
		if bubble.get_parent() != panel:
			bubble.reparent(panel)
			panel.move_child(bubble, 0)
		bubble_head.visible = true
		mob_bar.visible = false
		pr = Rect2(vs.x * 0.02, vs.y * 0.17, vs.x * 0.42, vs.y * 0.83)
		var pan := Rect2(vs.x * 0.46, bar_h + 14, vs.x * 0.52, vs.y - bar_h - 24)
		mic_panel.size = Vector2(pan.size.x, 0)
		var mh2 := mic_panel.get_combined_minimum_size().y
		mic_panel.size = Vector2(pan.size.x, mh2)
		mic_panel.position = Vector2(pan.position.x, pan.end.y - mh2)
		panel_scroll.position = pan.position
		panel_scroll.size = Vector2(pan.size.x, pan.size.y - mh2 - 10)
		panel.custom_minimum_size = Vector2(pan.size.x - 14, 0)
	for c in [bg, fg]:
		c.position = Vector2.ZERO
		c.size = vs
		c.focus = pr
		c.queue_redraw()
	person.position = pr.position
	person.size = pr.size
	_layout_mates()
	fade.position = Vector2.ZERO
	fade.size = vs
	for tc in [menu_card, story_card]:
		if tc:
			tc.custom_minimum_size = Vector2(min(vs.x * 0.94, 860.0), 0)
	if was_portrait != portrait:
		_update_thai()
	if clip_on:
		var n := _finale_rect() if phase == "finale" else _clip_rect()
		_js("SEA.placeClip(%f,%f,%f,%f)" % [n.position.x, n.position.y, n.size.x, n.size.y])


# ตัวละครอื่นที่ยืนอยู่ด้วยในฉาก ("with" ในไฟล์เนื้อเรื่อง) เป็นลูกของ person จึงซ่อน/แสดงพร้อมกัน
func _set_mates(ids: Array, mood: String) -> void:
	for m in mates:
		m.queue_free()
	mates.clear()
	for w in ids:
		var m := Control.new()
		m.set_script(load("res://scripts/person.gd"))
		m.mouse_filter = Control.MOUSE_FILTER_IGNORE
		m.show_behind_parent = true
		person.add_child(m)
		m.set_who(w)
		m.mood = mood
		mates.append(m)
	_layout_mates()


func _layout_mates() -> void:
	for i in mates.size():
		var sz := person.size * Vector2(1.0, 0.94)
		var dx := person.size.x * (-0.27 if i == 0 else 0.27)
		mates[i].size = sz
		mates[i].position = Vector2(dx, person.size.y - sz.y)


func _clip_rect() -> Rect2:
	var vs := get_viewport_rect().size
	var r := Rect2(person.position, person.size)
	# มือถือ: ถ้าเปิดดูคำพูด/คำแปล ให้วิดีโออยู่เหนือกล่องข้อความ (วิดีโออยู่ชั้นบนสุดของหน้าเว็บ)
	if portrait and bubble.visible:
		r.size.y = max(80.0, bubble.position.y - r.position.y - 6)
	# วิดีโอแนวตั้ง 9:16 หรือแนวนอนตามพื้นที่
	var w: float = min(r.size.x, r.size.y * (0.75 if not portrait else 1.4))
	var h := r.size.y * (0.92 if not portrait else 1.0)
	var x := r.position.x + (r.size.x - w) / 2
	var y := r.position.y + (r.size.y - h) / 2
	return Rect2(x / vs.x, y / vs.y, w / vs.x, h / vs.y)


# ======================= ลำดับเกม =======================
func _start_game() -> void:
	story.reset()
	stats = {"lines": 0, "tries": 0, "retries": 0}
	_update_notebook_btn()
	var tw := create_tween()
	tw.tween_property(title_screen, "modulate:a", 0.0, 0.4)
	tw.tween_callback(func(): title_screen.visible = false)
	cur_speaker = ""
	_go(story.data["start"])


func _go(next: String) -> void:
	var id := story.resolve(next)
	var sp: String = story.node(id)["speaker"]
	if sp != cur_speaker and cur_speaker != "":
		phase = "busy"
		_clear_options()
		fade_label.text = T("ไปคุยกับ ") + story.character(sp)["name"] + " ..."
		var tw := create_tween()
		tw.tween_property(fade, "modulate:a", 1.0, 0.35)
		tw.tween_interval(0.45)
		tw.tween_callback(func(): _show_node(id))
		tw.tween_property(fade, "modulate:a", 0.0, 0.35)
	else:
		_show_node(id)


func _show_node(id: String) -> void:
	cur_id = id
	var n: Dictionary = story.node(id)
	var sp: String = n["speaker"]
	cur_speaker = sp
	var ch := story.character(sp)
	var place: String = n.get("place", ch["place"])
	bg.set_place(place)
	fg.set_place(place)
	person.set_who(sp)
	person.mood = n.get("mood", "normal")
	_set_mates(n.get("with", []), person.mood)
	var fresh := story.apply(id)
	stats["lines"] += 1
	name_label.text = ch["name"] + "  ·  " + T(ch["role"])
	mob_name.text = ch["name"]
	mob_line = false
	mob_tr = false
	en_label.text = n["en"]
	en_label.visible_ratio = 0.0
	var tw := create_tween()
	tw.tween_property(en_label, "visible_ratio", 1.0, clamp(n["en"].length() * 0.025, 0.6, 3.0))
	th_label.text = T(n["th"])
	_update_thai()
	_clear_options()
	# สร้างช้อยไว้ก่อนแต่ซ่อนไว้ จอมือถือจะได้จัดที่ทางคงที่ ไม่กระโดดตอนช้อยโผล่
	if not n.get("ending", false):
		cur_opts = story.options_for(id)
		_build_cards()
		opts_box.modulate.a = 0.0
		panel.get_node("AnswerLabel").modulate.a = 0.0
	fails = 0
	silent = 0
	limit = limit_start
	type_show_btn.visible = false
	type_row.visible = web and not has_sr
	heard_label.text = ""
	_update_notebook_btn()
	if fresh.size() > 0:
		var lines: Array = []
		for c in fresh:
			lines.append("+ " + T(story.clue_text(c)))
		_toast(T("ได้เบาะแสใหม่!\n") + "\n".join(lines))
		var pt := create_tween()
		pt.tween_property(notebook_btn, "scale", Vector2(1.15, 1.15), 0.15)
		pt.tween_property(notebook_btn, "scale", Vector2.ONE, 0.2)
	if n.get("item", "") == "key":
		_toast(T("ได้กุญแจและเงินสดคืนแล้ว!"))
	_say_line()


func _say_line() -> void:
	phase = "speaking"
	hint_label.text = T("กำลังฟังตัวละครพูด...")
	mic_btn.disabled = true
	mic_bar.value = 0.0
	var n: Dictionary = story.node(cur_id)
	clip_on = false
	if web and bool(_js("SEA.hasClip(%s)" % _q(cur_id))):
		var r := _clip_rect()
		clip_on = bool(_js("SEA.playClip(%s,%f,%f,%f,%f,%s,%s,%f)" % [_q(cur_id), r.position.x, r.position.y, r.size.x, r.size.y,
			_q(n["en"]), _q(story.character(cur_speaker)["gender"]), 0.78 if slow else 0.95]))
	if clip_on:
		person.visible = false
		speak_wait = 0.5
	else:
		person.visible = true
		_speak(n["en"], story.character(cur_speaker)["gender"])
		speak_wait = 0.4 if web else n["en"].length() * 0.05


func _speak(text: String, gender: String) -> void:
	if web:
		_js("SEA.speak(%s,%s,%f)" % [_q(text), _q(gender), 0.78 if slow else 0.95])


func _replay() -> void:
	if phase == "title" or cur_id == "":
		return
	if phase == "listening":
		_js("SEA.cancelListen()")
	if clip_on and bool(_js("SEA.replayClip()")):
		phase = "speaking"
		speak_wait = 0.5
		return
	_say_line_again()


func _say_line_again() -> void:
	var n: Dictionary = story.node(cur_id)
	phase = "speaking"
	mic_btn.disabled = true
	_speak(n["en"], story.character(cur_speaker)["gender"])
	speak_wait = 0.4 if web else n["en"].length() * 0.05


func _line_done() -> void:
	person.talking = false
	var n: Dictionary = story.node(cur_id)
	if n.get("ending", false):
		phase = "busy"
		get_tree().create_timer(1.0).timeout.connect(_play_finale)
		return
	if story.solved() and not story.solved_shown:
		story.solved_shown = true
		phase = "busy"
		_show_conclusion()
		return
	_present_options()


func _present_options() -> void:
	if cards.is_empty():
		cur_opts = story.options_for(cur_id)
		_build_cards()
	var tw := create_tween().set_parallel()
	tw.tween_property(opts_box, "modulate:a", 1.0, 0.3)
	tw.tween_property(panel.get_node("AnswerLabel"), "modulate:a", 1.0, 0.3)
	phase = "choose"
	mic_btn.disabled = false
	if web and has_sr:
		# ต้องกด "เริ่มพูด" เองทุกครั้ง ไมค์ไม่เปิดเอง
		hint_label.text = T("กด \"เริ่มพูด\" แล้วพูดประโยคที่เลือก")
	else:
		hint_label.text = T("พิมพ์ประโยคที่อยากตอบ แล้วกดส่ง")
		type_row.visible = true
		type_input.grab_focus()
		type_input.edit()
		call_deferred("_layout")


func _clear_options() -> void:
	for c in opts_box.get_children():
		opts_box.remove_child(c)
		c.queue_free()
	cards.clear()
	cur_opts = []
	panel.get_node("AnswerLabel").visible = false


func _build_cards() -> void:
	panel.get_node("AnswerLabel").visible = true
	panel.get_node("AnswerLabel").text = T("พูดตอบ (อ่านให้ครบทุกคำ):") if cur_opts.size() > 1 else T("พูดประโยคนี้ให้ครบทุกคำ:")
	var i := 0
	for o in cur_opts:
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _card_style(Color.WHITE, Color("e8ddd2")))
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var idx := i
		card.gui_input.connect(func(ev): _card_input(ev, idx))
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 14)
		h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(h)
		var num := _label(str(i + 1), 26, Color.WHITE, font_title)
		num.autowrap_mode = TextServer.AUTOWRAP_OFF
		num.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		num.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		num.custom_minimum_size = Vector2(38, 38)
		var nb := StyleBoxFlat.new()
		nb.bg_color = C_NAVY
		nb.set_corner_radius_all(22)
		num.add_theme_stylebox_override("normal", nb)
		num.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(num)
		var v := VBoxContainer.new()
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(v)
		var en := RichTextLabel.new()
		en.bbcode_enabled = true
		en.fit_content = true
		en.scroll_active = false
		en.mouse_filter = Control.MOUSE_FILTER_IGNORE
		en.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		en.add_theme_font_override("normal_font", font_bold)
		en.add_theme_font_size_override("normal_font_size", 25)
		en.add_theme_color_override("default_color", C_INK)
		en.text = _marked(o["en"], null, false)
		v.add_child(en)
		var th := _label(T(o["th"]), 18, C_MUTED)
		th.mouse_filter = Control.MOUSE_FILTER_IGNORE
		th.visible = _th_on()
		th.name = "TH"
		v.add_child(th)
		var hear := _label(T("ฟัง"), 16, C_MUTED)
		hear.autowrap_mode = TextServer.AUTOWRAP_OFF
		hear.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		hear.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(hear)
		opts_box.add_child(card)
		cards.append({"card": card, "en": en})
		card.modulate.a = 0.0
		card.position.x += 30
		var tw := create_tween()
		tw.tween_interval(0.08 * i)
		tw.tween_property(card, "modulate:a", 1.0, 0.25)
		i += 1
	panel_scroll.scroll_vertical = 0


func _card_style(col: Color, border: Color) -> StyleBoxFlat:
	var sb := _panel_style(col, 20)
	sb.border_color = border
	sb.set_border_width_all(3)
	sb.shadow_size = 6
	sb.content_margin_top = 7
	sb.content_margin_bottom = 7
	sb.content_margin_left = 14
	return sb


func _card_input(ev: InputEvent, idx: int) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		if phase == "listening":
			_js("SEA.cancelListen()")
			phase = "choose"
			_set_mic_ui(false)
			hint_label.text = T("ฟังตัวอย่าง แล้วกด \"เริ่มพูด\"")
		if phase == "choose" and idx < cur_opts.size():
			_speak(cur_opts[idx]["en"], "f")


func _marked(text: String, marks, show_missing: bool) -> String:
	var toks := text.split(" ", false)
	var out: Array = []
	for i in toks.size():
		var w := toks[i].replace("[", "(").replace("]", ")")
		if marks != null and i < marks.size():
			if marks[i]:
				w = "[color=#2b8a3e]" + w + "[/color]"
			elif show_missing:
				w = "[color=#c92a2a][u]" + w + "[/u][/color]"
		out.append(w)
	return " ".join(out)


func _paint_marks(marks, show_missing: bool, best := -1) -> void:
	for i in cards.size():
		var m = null
		if marks != null and i < marks.size():
			m = marks[i]
		var miss := show_missing and (best == -1 or best == i)
		cards[i]["en"].text = _marked(cur_opts[i]["en"], m, miss)


# ======================= ไมโครโฟน =======================
func _set_mic_ui(on: bool) -> void:
	mic_btn.text = T("หยุด / ส่ง") if on else T("เริ่มพูด")
	var col := C_BAD if on else C_ACCENT
	var sb: StyleBoxFlat = theme.get_stylebox("normal", "Button").duplicate()
	sb.bg_color = col
	mic_btn.add_theme_stylebox_override("normal", sb)
	mic_btn.add_theme_stylebox_override("hover", sb)


func _on_mic() -> void:
	if phase == "listening":
		_js("SEA.stopListen()")
		hint_label.text = T("กำลังตรวจ...")
		return
	if phase == "choose":
		if web and bool(_js("SEA.isBrave()")):
			_brave_warning()
			return
		if web and has_sr:
			_start_listening()
		else:
			_show_typing()


# Brave มีตัวฟังเสียงแต่ใช้งานไม่ได้จริง (ขึ้น network error) เลยบอกให้เปลี่ยนเบราว์เซอร์
func _brave_warning() -> void:
	hint_label.text = T("เบราว์เซอร์นี้ไม่รองรับการฟังเสียง ใช้ Edge, Chrome หรือ Safari แทน")
	type_row.visible = true
	call_deferred("_layout")
	_overlay(func(v: VBoxContainer, dim: Control):
		var t := _label(T("ไม่รองรับเบราว์เซอร์ Brave"), 34, C_BAD, font_title)
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(t)
		v.add_child(_label(T("Brave ปิดระบบฟังเสียงพูดไว้ เกมเลยฟังเสียงของคุณไม่ได้ กรุณาเปิดเกมนี้ใน Edge, Chrome หรือ Safari แทน ระหว่างนี้พิมพ์คำตอบในช่องด้านล่างแทนการพูดได้"), 22, C_INK))
		var b := _button(T("ตกลง"), _close_brave.bind(dim), C_ACCENT, 26)
		v.add_child(b)
		b.call_deferred("grab_focus"))


func _close_brave(dim: Control) -> void:
	dim.queue_free()
	type_input.grab_focus()
	type_input.edit()


func _start_listening() -> void:
	if not (web and has_sr):
		return
	var texts: Array = []
	for o in cur_opts:
		texts.append(o["en"])
	var ok = _js("SEA.listen(%s,%f)" % [_q(JSON.stringify(texts)), limit])
	if not ok:
		hint_label.text = T("เปิดไมค์ไม่ได้ ลองกด \"เริ่มพูด\" อีกครั้ง หรือพิมพ์แทน")
		type_show_btn.visible = true
		return
	phase = "listening"
	stats["tries"] += 1
	_set_mic_ui(true)
	heard_label.text = T("กำลังฟัง...")


func _poll_mic() -> void:
	var raw = _js("SEA.poll()")
	if raw == null:
		return
	var st = JSON.parse_string(str(raw))
	if typeof(st) != TYPE_DICTIONARY:
		return
	var lim: float = max(1.0, float(st.get("limit", limit)))
	match st["mode"]:
		"listening":
			mic_bar.value = float(st["left"]) / lim
			hint_label.text = T("พูดได้เลย... เหลือ %d วินาที") % int(ceil(float(st["left"])))
			heard_label.text = (T("ได้ยิน: ") + st["heard"]) if st["heard"] != "" else T("กำลังฟัง...")
			if st["marks"] != null:
				_paint_marks(st["marks"], false)
		"done":
			_set_mic_ui(false)
			heard_label.text = T("ได้ยิน: ") + st["heard"]
			_choose(int(st["best"]), st["marks"])
		"fail":
			_set_mic_ui(false)
			_failed(st)
		"error":
			_set_mic_ui(false)
			phase = "choose"
			heard_label.text = ""
			mic_bar.value = 0.0
			var msg := T("ไมค์มีปัญหา ลองใหม่ หรือพิมพ์แทน")
			match str(st.get("msg", "")):
				"denied": msg = T("ไม่ได้รับอนุญาตให้ใช้ไมค์ พิมพ์คำตอบแทนได้")
				"network": msg = T("ต่อระบบฟังเสียงไม่ได้ กด \"เริ่มพูด\" ลองใหม่ หรือพิมพ์แทน")
				"nomic": msg = T("ไม่พบไมโครโฟน พิมพ์คำตอบแทนได้")
			hint_label.text = msg
			type_row.visible = true
			_js("SEA.cancelListen()")
		"idle":
			pass


func _failed(st: Dictionary) -> void:
	phase = "choose"
	fails += 1
	stats["retries"] += 1
	var said: String = st.get("heard", "")
	if said == "":
		silent += 1
		heard_label.text = T("ไม่ได้ยินเสียงเลย")
	else:
		silent = 0
		heard_label.text = T("ได้ยิน: ") + said
	_paint_marks(st["marks"], said != "", int(st.get("best", -1)) if said != "" else -1)
	limit = min(_limit_max(), limit + LIMIT_STEP)
	if fails >= SHOW_TYPE_AFTER:
		type_show_btn.visible = true
	if silent >= 2:
		hint_label.text = T("กด \"เริ่มพูด\" เมื่อพร้อม")
		return
	hint_label.text = T("ยังไม่ครบ คำสีแดงคือคำที่ขาด กด \"เริ่มพูด\" เพื่อลองใหม่ (ได้เวลาเพิ่มเป็น %d วินาที)") % int(limit)


func _show_typing() -> void:
	type_row.visible = true
	type_input.grab_focus()
	type_input.edit()
	call_deferred("_layout")


func _submit_typed() -> void:
	if phase != "choose" and phase != "listening":
		return
	var text := type_input.text.strip_edges()
	if text == "":
		return
	if phase == "listening":
		_js("SEA.cancelListen()")
		_set_mic_ui(false)
	var texts: Array = []
	for o in cur_opts:
		texts.append(o["en"])
	var res: Dictionary
	if web:
		res = JSON.parse_string(str(_js("SEA.check(%s,%s)" % [_q(JSON.stringify(texts)), _q(text)])))
	else:
		res = _local_check(texts, text)
	stats["tries"] += 1
	if res["ok"]:
		type_input.text = ""
		_choose(int(res["best"]), res["marks"])
	else:
		phase = "choose"
		fails += 1
		_paint_marks(res["marks"], true, int(res["best"]))
		hint_label.text = T("ยังไม่ครบ คำสีแดงคือคำที่ขาด")


func _local_check(texts: Array, text: String) -> Dictionary:
	var norm := func(s: String) -> String:
		return s.to_lower().replace(".", "").replace(",", "").replace("?", "").replace("!", "").strip_edges()
	for i in texts.size():
		if norm.call(texts[i]) == norm.call(text):
			return {"ok": true, "best": i, "marks": null}
	return {"ok": false, "best": 0, "marks": null}


func _choose(idx: int, marks) -> void:
	phase = "busy"
	mic_btn.disabled = true
	_paint_marks(marks, false)
	hint_label.text = T("เยี่ยม!")
	mic_bar.value = 0.0
	for i in cards.size():
		var c: PanelContainer = cards[i]["card"]
		if i == idx:
			c.add_theme_stylebox_override("panel", _card_style(Color("ebfbee"), C_OK))
			var tw := create_tween()
			tw.tween_property(c, "scale", Vector2(1.03, 1.03), 0.12)
			tw.tween_property(c, "scale", Vector2.ONE, 0.15)
		else:
			c.modulate.a = 0.35
	var next: String = cur_opts[idx]["next"]
	if web and clip_on:
		_js("SEA.stopClip()")
		clip_on = false
	get_tree().create_timer(0.8).timeout.connect(func(): _go(next))


# ======================= ทุกเฟรม =======================
func _process(delta: float) -> void:
	match phase:
		"speaking":
			speak_wait -= delta
			var busy := false
			if web:
				if clip_on:
					var cs := str(_js("SEA.clipState()"))
					if cs == "failed":
						# เล่นคลิปไม่ได้: กลับไปใช้ตัวละครวาด + เสียงอ่าน
						clip_on = false
						person.visible = true
						var n: Dictionary = story.node(cur_id)
						_speak(n["en"], story.character(cur_speaker)["gender"])
						speak_wait = 0.4
						busy = true
					else:
						busy = cs == "playing" or bool(_js("SEA.isSpeaking()"))
				else:
					busy = bool(_js("SEA.isSpeaking()"))
			person.talking = busy if web else speak_wait > 0.0
			if speak_wait <= 0.0 and not busy:
				_line_done()
		"finale":
			if str(_js("SEA.clipState()")) != "playing":
				_finale_done()
		"listening":
			_poll_mic()


# ======================= แปลไทย / สมุดเบาะแส / แจ้งเตือน =======================
func _toggle_thai() -> void:
	show_th = not show_th
	_update_thai()


func _th_on() -> bool:
	if lang == "en":
		return false
	return mob_tr if portrait else show_th


func _update_thai() -> void:
	thai_btn.text = T("แปลไทย: ") + (T("เปิด") if show_th else T("ปิด"))
	thai_btn.visible = not portrait and lang != "en"
	tr_btn.visible = lang != "en"
	var on := _th_on()
	th_label.visible = on
	for c in cards:
		var th = c["card"].find_child("TH", true, false)
		if th:
			th.visible = on
	if portrait:
		en_label.visible = mob_line
		bubble.visible = mob_line or mob_tr
		line_btn.text = T("ซ่อนคำพูด") if mob_line else T("ดูคำพูด")
		tr_btn.text = T("ซ่อนคำแปล") if mob_tr else T("ดูคำแปล")
	else:
		en_label.visible = true
		bubble.visible = true
	_queue_layout()


# ปุ่มแถวบนของมือถือ: ถ้าภาษาที่เลือกข้อความยาว ให้ลดขนาดตัวอักษรและขอบปุ่มจนพอดีจอ
func _fit_mob_bar(w: float) -> void:
	var btns: Array = []
	for c in mob_bar.get_children():
		if c is Button:
			btns.append(c)
	for step in range(0, 9):
		var fs := 20 - step
		var pad := 22 - step * 2
		for b in btns:
			b.add_theme_font_size_override("font_size", fs)
			for st in ["normal", "hover", "pressed", "focus", "disabled"]:
				var sb = b.get_theme_stylebox(st)
				if sb is StyleBoxFlat:
					if not b.has_theme_stylebox_override(st) or sb.content_margin_left != pad:
						var nsb: StyleBoxFlat = sb.duplicate()
						nsb.content_margin_left = pad
						nsb.content_margin_right = pad
						b.add_theme_stylebox_override(st, nsb)
		if mob_bar.get_combined_minimum_size().x <= w:
			return


func _queue_layout() -> void:
	if _layout_queued:
		return
	_layout_queued = true
	call_deferred("_layout")


func _update_notebook_btn() -> void:
	notebook_btn.text = T("สมุดเบาะแส %d/%d") % [story.found.size(), story.data["clues"].size()]


func _toast(text: String) -> void:
	toast.modulate.a = 0.0
	toast_label.text = text
	var vs := get_viewport_rect().size
	toast_label.custom_minimum_size = Vector2(min(vs.x * 0.8, 620.0) if portrait else min(person.size.x * 0.85, 480.0), 0)
	await get_tree().process_frame
	toast.size = toast.get_combined_minimum_size()
	if portrait:
		toast.position = Vector2(vs.x * 0.5 - toast.size.x * 0.5, person.position.y + 4)
	else:
		toast.position = Vector2(person.position.x + 10, 80)
	# คลิปวิดีโออยู่ชั้นบนสุดของหน้าเว็บ ย้ายป้ายเบาะแสไม่ให้โดนวิดีโอบัง
	if clip_on:
		var c := _clip_rect()
		var cr := Rect2(c.position * vs, c.size * vs)
		if portrait:
			var y: float = min(cr.end.y + 8, mic_panel.position.y - toast.size.y - 6)
			toast.position = Vector2(vs.x * 0.5 - toast.size.x * 0.5, y)
		elif cr.position.x - person.position.x < toast.size.x + 16:
			toast.position = Vector2(panel_scroll.global_position.x + 10, panel_scroll.global_position.y + 10)
	var tw := create_tween()
	tw.tween_property(toast, "modulate:a", 1.0, 0.25)
	tw.tween_interval(3.2)
	tw.tween_property(toast, "modulate:a", 0.0, 0.5)


func _overlay(build: Callable) -> Control:
	var dim := ColorRect.new()
	dim.color = Color(0.05, 0.07, 0.12, 0.72)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay_layer.add_child(dim)
	if web and clip_on:
		_js("SEA.setClipVisible(false)")
		dim.tree_exiting.connect(func():
			if clip_on and overlay_layer.get_child_count() <= 1:
				_js("SEA.setClipVisible(true)"))
	var sc := ScrollContainer.new()
	sc.set_anchors_preset(Control.PRESET_FULL_RECT)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	dim.add_child(sc)
	var cc := CenterContainer.new()
	cc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.add_child(cc)
	var card := PanelContainer.new()
	var csb := _panel_style(Color("fffaf3"), 28)
	csb.content_margin_left = 34
	csb.content_margin_right = 34
	csb.content_margin_top = 24
	csb.content_margin_bottom = 26
	card.add_theme_stylebox_override("panel", csb)
	var vs := get_viewport_rect().size
	card.custom_minimum_size = Vector2(min(vs.x * 0.9, 760.0), 0)
	cc.add_child(card)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	card.add_child(v)
	build.call(v, dim)
	dim.modulate.a = 0.0
	create_tween().tween_property(dim, "modulate:a", 1.0, 0.25)
	return dim


func _open_notebook() -> void:
	if phase == "title":
		return
	_overlay(func(v: VBoxContainer, dim: Control):
		v.add_child(_label(T("สมุดเบาะแส"), 40, C_NAVY, font_title))
		v.add_child(_label(T("ได้แล้ว %d จาก %d ข้อ · ข้อที่มีดาวคือคำสารภาพสำคัญ") % [story.found.size(), story.data["clues"].size()], 20, C_MUTED))
		for c in story.data["clues"]:
			var got: bool = story.flags.has(c["id"])
			var txt: String = ("★ " if c.get("key", false) else "• ") + (T(c["th"]) if got else "? ? ?")
			v.add_child(_label(txt, 22, C_INK if got else Color("b5a99c"), font_bold if c.get("key", false) and got else null))
		v.add_child(_button(T("ปิด"), func(): dim.queue_free(), C_NAVY, 24)))


# คลิปปิดท้าย เล่นเฉพาะฉากจบที่มี "finale" ในไฟล์เนื้อเรื่อง ถ้าไม่มีไฟล์ก็ข้ามไปหน้าสรุปเลย
func _play_finale() -> void:
	var id: String = story.node(cur_id).get("finale", "")
	if not web or id == "" or not bool(_js("SEA.hasClip(%s)" % _q(id))):
		_show_ending()
		return
	finale_dim = ColorRect.new()
	finale_dim.color = Color("0d1220")
	finale_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay_layer.add_child(finale_dim)
	var skip := _button(T("ข้าม"), _finale_done, C_NAVY, 24)
	skip.custom_minimum_size = Vector2(150, 52)
	skip.anchor_left = 0.5
	skip.anchor_right = 0.5
	skip.anchor_top = 1.0
	skip.anchor_bottom = 1.0
	skip.offset_left = -75
	skip.offset_right = 75
	skip.offset_top = -74
	skip.offset_bottom = -20
	finale_dim.add_child(skip)
	var r := _finale_rect()
	clip_on = bool(_js("SEA.playClip(%s,%f,%f,%f,%f,'','',1,true)" % [_q(id), r.position.x, r.position.y, r.size.x, r.size.y]))
	phase = "finale"


# เกือบเต็มจอ เว้นที่ด้านล่างให้ปุ่มข้าม (สัดส่วน 0-1 ของจอ)
func _finale_rect() -> Rect2:
	var vs := get_viewport_rect().size
	var box := Vector2(vs.x - 24.0, vs.y - 100.0)
	var w: float = min(box.x, box.y * 16.0 / 9.0)
	var sz := Vector2(w, w * 9.0 / 16.0)
	return Rect2(Vector2((vs.x - sz.x) * 0.5, 12.0 + (box.y - sz.y) * 0.5) / vs, sz / vs)


func _finale_done() -> void:
	if phase != "finale":
		return
	phase = "busy"
	_js("SEA.stopClip()")
	clip_on = false
	person.visible = true
	finale_dim.queue_free()
	finale_dim = null
	_show_ending()


func _show_conclusion() -> void:
	var s: Dictionary = story.data["solve"]
	_overlay(func(v: VBoxContainer, dim: Control):
		var key := Control.new()
		key.set_script(load("res://scripts/key_icon.gd"))
		key.kind = cur_story["icon"]
		key.custom_minimum_size = Vector2(0, 100)
		v.add_child(key)
		v.add_child(_label(T(s["title"]), 36, C_ACCENT, font_title))
		for r in s["reasons"]:
			v.add_child(_label("• " + T(r), 24, C_INK))
		v.add_child(_label(T("ตอนนี้ทุกคนจะบอกให้คุณกลับไปหา Jack"), 20, C_MUTED))
		var b := _button(T("ไปต่อ"), _close_conclusion.bind(dim), C_ACCENT, 28)
		v.add_child(b)
		b.call_deferred("grab_focus"))


func _show_ending() -> void:
	var total: int = story.data["clues"].size()
	_overlay(func(v: VBoxContainer, dim: Control):
		var key := Control.new()
		key.set_script(load("res://scripts/key_icon.gd"))
		key.kind = cur_story["icon"]
		key.custom_minimum_size = Vector2(0, 140)
		v.add_child(key)
		var t := _label(T("คดีปิดแล้ว!"), 56, C_ACCENT, font_title)
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(t)
		var en: Dictionary = story.node(cur_id)
		if en.has("end_title"):
			var et := _label(T(en["end_title"]), 30, C_NAVY, font_title)
			et.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			v.add_child(et)
		v.add_child(_label(T(en.get("end_text", cur_story["end"])), 26, C_INK, font_bold))
		v.add_child(_label(T("บทสนทนาที่ผ่านมา: %d ฉาก\nเบาะแสที่เก็บได้: %d / %d\nพูดตอบทั้งหมด: %d ครั้ง (ต้องพูดซ้ำ %d ครั้ง)") % [stats["lines"], story.found.size(), total, stats["tries"], stats["retries"]], 24, C_MUTED))
		var b := _button(T("เล่นอีกครั้ง"), _close_ending.bind(dim), C_ACCENT, 30)
		v.add_child(b)
		b.call_deferred("grab_focus"))


func _close_conclusion(dim: Control) -> void:
	dim.queue_free()
	_present_options()


func _close_ending(dim: Control) -> void:
	dim.queue_free()
	_restart()


func _restart() -> void:
	phase = "title"
	title_screen.visible = true
	title_screen.modulate.a = 1.0
	_show_menu()
	cur_id = ""
	cur_speaker = ""
	_set_mates([], "normal")
	_clear_options()
	en_label.text = ""
	th_label.text = ""
	name_label.text = ""
	person.visible = true
	if web:
		_js("SEA.stopClip()")
		_js("SEA.stopSpeak()")
