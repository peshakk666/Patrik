extends RefCounted
## Jedna instance na uloženou hru. Vlastní ji správce světa.
const GUIDE := "svedek"
const HEARTH := "trosky_ohen"
var book: Dictionary
var history: Array = []
var active := false
var evidence: Array = []
var chosen := -1
var heard := {}
var martin_path := -1
var item := ""

func meet_martin(branch: int) -> bool:
	if not active or history.size() != 1 or branch < 0 or branch > 2:
		return false
	martin_path = branch
	return true

func take(id: String) -> bool:
	if not active or chosen >= 0 or item != "" or current().item.id != id:
		return false
	if history.size() == 1 and martin_path == -1:
		return false
	item = id
	return true

const STEPS := [["breh_a", "breh_b"], ["hlas_a", "hlas_b"], ["gesto"], ["nahon", "po_desti"], ["vzpominka"]]

func _init() -> void:
	var path: String = get_script().resource_path.get_base_dir().path_join("plameny.json")
	book = JSON.parse_string(FileAccess.get_file_as_string(path))
	assert(book.trials.size() == STEPS.size())

func current() -> Dictionary:
	if history.size() >= STEPS.size():
		return {}
	return book.trials[history.size()]

func offer(actor: String, place: String) -> String:
	if actor != GUIDE or place != HEARTH or current().is_empty():
		return ""
	active = true
	return current().question

func observe(event: String) -> bool:
	if not active or chosen >= 0 or item.is_empty():
		return false
	var steps: Array = STEPS[history.size()]
	if evidence.size() >= steps.size() or event != steps[evidence.size()]:
		return false
	evidence.append(event)
	return true

func decide(index: int) -> Dictionary:
	if not active or chosen >= 0 or index < 0 or index > 1:
		return {}
	if evidence != STEPS[history.size()]:
		return {}
	chosen = index
	return current().choices[index].duplicate(true)

func reflect(actor: String, place: String) -> String:
	if actor != GUIDE or place != HEARTH or chosen < 0:
		return ""
	return current().choices[chosen].reflection

func finish(actor: String, place: String, answer: String) -> bool:
	if reflect(actor, place).is_empty() or answer.strip_edges().is_empty():
		return false
	history.append({"choice":chosen, "answer":answer.strip_edges()})
	active = false
	item = ""
	evidence = []
	chosen = -1
	return true

func garden_memory() -> String:
	if history.size() < 4:
		return ""
	return book.trials[3].choices[history[3].choice].effect

func speak(id: String) -> Dictionary:
	for i in range(book.trials.size()):
		for voice in book.trials[i].voices:
			if id == voice.id:
				var count := int(heard.get(id, 0))
				heard[id] = count + 1
				var done := history.size() > i or (history.size() == i and chosen >= 0)
				var line: Dictionary = voice.quote if count % 2 == 0 else voice.extra
				return {"name":voice.name, "stage":voice.after if done else voice.before, "quote":line.duplicate()}
	return {}

func snapshot() -> Dictionary:
	return {"version":2,"item":item,"martin":martin_path,"history":history,"active":active,"evidence":evidence,"chosen":chosen,"heard":heard}.duplicate(true)

func valid_number(n: Variant) -> bool:
	return (typeof(n) == TYPE_INT or typeof(n) == TYPE_FLOAT) and is_finite(float(n)) and float(n) == floor(float(n))

func restore(d: Dictionary) -> bool:
	if d.get("version") != 2 or not d.get("history") is Array or not d.get("active") is bool:
		return false
	if not d.get("evidence") is Array or not d.get("heard") is Dictionary or not valid_number(d.get("chosen")):
		return false
	var n: int = d.history.size()
	if n > STEPS.size() or (d.active and n == STEPS.size()) or d.chosen < -1 or d.chosen > 1:
		return false
	if not d.active and (d.chosen != -1 or not d.evidence.is_empty()):
		return false
	if d.active:
		if d.evidence != STEPS[n].slice(0, d.evidence.size()):
			return false
		if d.chosen != -1 and d.evidence != STEPS[n]:
			return false
	for h in d.history:
		if not h is Dictionary or not valid_number(h.get("choice")) or h.choice < 0 or h.choice > 1:
			return false
		if not h.get("answer") is String or h.answer.strip_edges().is_empty():
			return false
	for count in d.heard.values():
		if not valid_number(count) or count < 0:
			return false
	if not valid_number(d.get("martin")) or d.martin < -1 or d.martin > 2 or not d.get("item") is String:
		return false
	if d.item != "" and (not d.active or d.item != book.trials[n].item.id):
		return false
	if d.item == "" and not d.evidence.is_empty():
		return false
	if (n > 1 or (n == 1 and d.item != "")) and d.martin < 0:
		return false
	martin_path = int(d.martin)
	item = d.item
	history = d.history.duplicate(true)
	for h in history:
		h.choice = int(h.choice)
	active = d.active
	evidence = d.evidence.duplicate()
	chosen = int(d.chosen)
	heard = d.heard.duplicate()
	return true
