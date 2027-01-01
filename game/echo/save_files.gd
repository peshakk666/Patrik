extends RefCounted

# Both generations of the campaign use JSON. Never replace a structurally
# incompatible save (including an unknown future version) with a new run.
static func filename(slot):
	return "user://byti2-"+slot+".json"

static func source(slot):
	var current=filename(slot)
	return current if FileAccess.file_exists(current) else "user://byti-"+slot+".json"

static func unreadable(slot):
	var path=filename(slot)
	var f=FileAccess.open(path,FileAccess.READ)
	if not f:return false
	var body=f.get_as_text()
	return JSON.new().parse(body)!=OK

static func write(slot,record,prior,from_backup):
	var path=filename(slot)
	var backup=filename(slot+".bak")
	var move_to=backup
	var exists=FileAccess.file_exists(path)
	if exists:
		if prior.is_empty():
			if not from_backup or not unreadable(slot):return false
			# Preserve both the last usable backup and the broken original.
			move_to=path+".invalid-"+str(record.serial)
			if FileAccess.file_exists(move_to):return false
		elif not prior.memory.get("observatory",{}).has("veil") and not FileAccess.file_exists(path+".v5"):
			if DirAccess.copy_absolute(path,path+".v5")!=OK:return false
	var temp=path+".new"
	var out=FileAccess.open(temp,FileAccess.WRITE)
	if not out:return false
	var bytes=JSON.stringify(record).to_utf8_buffer()
	var ok=out.store_buffer(bytes)
	out.flush()
	ok=ok and out.get_error()==OK
	out.close()
	# Check the actual bytes before rotating either of the playable files.
	if not ok or FileAccess.get_file_as_bytes(temp)!=bytes:
		DirAccess.remove_absolute(temp)
		return false
	if exists and DirAccess.rename_absolute(path,move_to)!=OK:
		DirAccess.remove_absolute(temp)
		return false
	if DirAccess.rename_absolute(temp,path)!=OK:
		if exists:DirAccess.rename_absolute(move_to,path)
		return false
	return true

static func numbers(d,keys):
	for key in keys:
		if d.has(key) and (not d[key] is float or not is_finite(d[key])):return false
	return true

static func dictionaries(d,keys):
	for key in keys:
		if d.has(key) and not d[key] is Dictionary:return false
	return true

static func valid_extensions(s,story,quests):
	if not numbers(s,["serial","pitch"]) or not dictionaries(s,["village_view"]):return false
	if not numbers(s.get("village_view",{}),["yaw","pitch","iso_pitch","zoom","mode"]):return false
	var m=s.memory
	if not dictionaries(m,["rpg","tracker","pilgrimage","wilderness","observatory"]):return false
	if not numbers(m,["awareness","time"]):return false
	if not numbers(m.get("tracker",{}),["voice","site","echo","ending"]):return false
	var trip=m.get("pilgrimage",{})
	if not numbers(trip,["phase","choice"]) or not trip.get("feathers",[]) is Array:return false
	if trip.get("phase",0.) not in [0.,1.,2.] or trip.get("choice",0.) not in [0.,1.]:return false
	var feathers=trip.get("feathers",[])
	if feathers.size()>4:return false
	for option in feathers:
		if option not in [0.,1.]:return false
	var wild=m.get("wilderness",{})
	if not numbers(wild,["pin","angle"]) or not dictionaries(wild,["found","meetings","visits","events","seen"]):return false
	var r=m.get("rpg",{})
	if not numbers(r,["version"]) or not dictionaries(r,["bag","log","choices","cave"]):return false
	if r.get("version",1)>2 or not r.get("underground",false) is bool:return false
	if not numbers(r.get("cave",{}),["x","depth","yaw","zoom","escort"]):return false
	if r.get("underground",false) and (s.village or not story.has("gate")):return false
	var choices=r.get("choices",{})
	if not numbers(choices,["escort"]):return false
	if choices.get("spring","roots") not in ["roots","stream"]:return false
	for id in choices:
		if quests.has(id) and quests[id].has("endings") and not quests[id].endings.has(choices[id]):return false
	for group in ["bag","log"]:
		var d=r.get(group,{})
		if not numbers(d,d.keys()):return false
		for id in d:
			var n=d[id]
			if n!=floorf(n):return false
			if group=="bag":
				if n<0 or n>9999:return false
			elif n< -1 or (quests.has(id) and n>quests[id].steps.size()):return false
	var obs=m.get("observatory",{})
	if not numbers(obs,["navigation","stone","planted_at"]) or not dictionaries(obs,["veil","side"]):return false
	var veil=obs.get("veil",{})
	if not dictionaries(veil,["garden","seen","found","souls"]):return false
	return numbers(veil.get("garden",{}),["bed"]) and obs.get("side",{}).is_empty()
