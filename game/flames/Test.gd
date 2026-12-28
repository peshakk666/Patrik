extends SceneTree
const PathState = preload("Cesta.gd")

func _init() -> void:
	for branch in range(32):
		var s = PathState.new()
		assert(s.offer("vjem0",s.HEARTH) == "")
		assert(s.offer(s.GUIDE,"les") == "")
		assert(s.speak("cin0").quote != s.speak("cin0").quote)
		for i in range(5):
			assert(not s.offer(s.GUIDE,s.HEARTH).is_empty())
			assert(s.decide(0).is_empty())
			assert(not s.observe("cizi"))
			assert(not s.observe(s.STEPS[i][0]))
			if i == 1:
				assert(not s.take(s.current().item.id))
				assert(s.meet_martin(branch % 3))
			assert(s.take(s.current().item.id))
			assert(not s.take(s.current().item.id))
			for step in s.STEPS[i]:
				assert(s.observe(step))
				assert(not s.observe(step))
			var pick = (branch >> i) & 1
			assert(not s.decide(pick).is_empty())
			assert(s.decide(1-pick).is_empty())
			var copy = PathState.new()
			assert(copy.restore(JSON.parse_string(JSON.stringify(s.snapshot()))))
			s = copy
			assert(not s.finish("cin1",s.HEARTH,"x"))
			assert(s.finish(s.GUIDE,s.HEARTH,"Nevím."))
			assert(not s.finish(s.GUIDE,s.HEARTH,"x"))
		assert(s.offer(s.GUIDE,s.HEARTH).is_empty())
		assert(s.garden_memory() == s.book.trials[3].choices[(branch >> 3) & 1].effect)
	print("ELOHIM OK / 32")
	quit()
