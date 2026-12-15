extends SceneTree
# ทดสอบเนื้อเรื่อง: สุ่มเดิน 2000 รอบ ต้องจบได้ทุกครั้ง และตัวเลือกไม่เกิน 4
func _init():
	var s = load("res://scripts/story.gd").new()
	var path: String = OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size() > 0 else "res://story.json"
	s.load_story(path)
	var endings := {}
	var ends := 0
	var max_steps := 0
	var bad := 0
	var opt_hist := {}
	for run in 2000:
		s.reset()
		var id: String = s.data["start"]
		var steps := 0
		while true:
			s.apply(id)
			if s.solved(): s.solved_shown = true
			var opts: Array = s.options_for(id)
			opt_hist[opts.size()] = opt_hist.get(opts.size(), 0) + 1
			if s.node(id).get("ending", false):
				ends += 1
				endings[id] = endings.get(id, 0) + 1
				break
			if opts.is_empty() or opts.size() > 4:
				print("BAD at ", id, " opts ", opts.size()); bad += 1; break
			id = s.resolve(opts[randi() % opts.size()]["next"])
			steps += 1
			if steps > 400:
				print("STUCK path at ", id, " found ", s.found); bad += 1; break
		max_steps = max(max_steps, steps)
	print("endings=", endings, " ends=", ends, " bad=", bad, " max_steps=", max_steps, " opts=", opt_hist)
	quit()
