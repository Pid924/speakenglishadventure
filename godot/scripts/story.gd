class_name Story
extends RefCounted
## เนื้อเรื่องและสถานะเบาะแส อ่านจาก res://story.json
## เงื่อนไข (need) เป็นรายการชื่อ: ชื่อฉากที่เคยเห็น, ชื่อเบาะแส หรือ flag ใส่ ! ข้างหน้าเพื่อแปลว่า "ยังไม่มี"

const MAX_OPTIONS := 4

var data: Dictionary = {}
var nodes: Dictionary = {}
var flags: Dictionary = {}       # ชื่อ -> true (ฉากที่เห็นแล้ว + เบาะแส + flag)
var found: Array = []            # เบาะแสที่ได้ ตามลำดับ
var solved_shown := false


func load_story(path := "res://story.json") -> void:
	var f := FileAccess.open(path, FileAccess.READ)
	data = JSON.parse_string(f.get_as_text())
	nodes = data["nodes"]
	reset()


func reset() -> void:
	flags.clear()
	found.clear()
	solved_shown = false


func has(tok: String) -> bool:
	if tok.begins_with("!"):
		return not flags.has(tok.substr(1))
	return flags.has(tok)


func ok(need) -> bool:
	if need == null:
		return true
	for t in need:
		if not has(str(t)):
			return false
	return true


func node(id: String) -> Dictionary:
	return nodes[id]


func character(cid: String) -> Dictionary:
	return data["characters"][cid]


## เปิดฉาก: บันทึกว่าเห็นแล้ว และคืนรายการเบาะแสใหม่
func apply(id: String) -> Array:
	var n: Dictionary = nodes[id]
	flags[id] = true
	for fl in n.get("flags", []):
		flags[fl] = true
	var fresh: Array = []
	for c in n.get("clues", []):
		if not flags.has(c):
			flags[c] = true
			found.append(c)
			fresh.append(c)
	return fresh


func solved() -> bool:
	if not data.has("solve"):
		return false
	return ok(data["solve"]["need"])


## ไปหาตัวละคร: เลือกฉากตามเบาะแสที่มี
func visit(cid: String) -> String:
	for r in data["visits"][cid]:
		var nid: String = r["node"]
		if not r.get("repeat", false) and flags.has(nid):
			continue
		if ok(r.get("need")):
			return nid
	return data["visits"][cid][-1]["node"]


## คำถามที่ถามตัวละครนี้ได้ตอนนี้
func questions_for(cid: String) -> Array:
	var out: Array = []
	for q in data["questions"].get(cid, []):
		if not flags.has(q["next"]) and ok(q.get("need")):
			out.append({"en": q["en"], "th": q["th"], "next": q["next"]})
	return out


## ไปหาตัวละครนี้แล้วจะเจอเรื่องใหม่ไหม
func has_new(cid: String) -> bool:
	var v := visit(cid)
	var repeat := false
	for r in data["visits"][cid]:
		if r["node"] == v:
			repeat = r.get("repeat", false)
	if not repeat and not flags.has(v):
		return true
	return questions_for(cid).size() > 0


func options_for(id: String) -> Array:
	var n: Dictionary = nodes[id]
	if n.get("ending", false):
		return []
	if solved() and not n.get("final", false):
		return [data["solve"]["option"]]
	if n.get("lock", false):
		# ช้อยที่มี need จะโผล่เมื่อเงื่อนไขครบ เรียงตามความสำคัญ เอาไม่เกิน 4
		var lk: Array = n["options"].filter(func(o): return ok(o.get("need")))
		return lk.slice(0, MAX_OPTIONS).duplicate(true)
	var cur: String = n["speaker"]
	var out: Array = []
	for o in n.get("options", []):
		out.append(o)
	for q in questions_for(cur):
		out.append(q)
	# ทางเดินไปหาคนอื่น: คนที่มีเรื่องใหม่มาก่อน
	var others: Array = []
	for cid in ["steve", "cherry", "jack", "lina"]:
		if cid != cur:
			others.append(cid)
	var fresh := others.filter(func(c): return has_new(c))
	var rest := others.filter(func(c): return not has_new(c))
	for cid in fresh + rest:
		if out.size() >= MAX_OPTIONS:
			break
		var m: Dictionary = data["moves"][cid]
		out.append({"en": m["en"], "th": m["th"], "next": "visit:" + cid})
	return out


func resolve(next: String) -> String:
	if next.begins_with("visit:"):
		return visit(next.substr(6))
	return next


func clue_text(cid: String) -> String:
	for c in data["clues"]:
		if c["id"] == cid:
			return c["th"]
	return cid
