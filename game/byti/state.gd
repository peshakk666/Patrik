extends RefCounted
# All story flags are projections of the validated path, including after reload.
const FIRE="trosky.fire"
const FILE="res://byti/project.json"
static var db=JSON.parse_string(FileAccess.get_file_as_string(FILE))
var node="ohen.intro"
var flags={}
var history=[]
var visiting=false
var revision=0
var seen={}
var steps={}
var completed=[]
func scene():
	return db.scenes[node]
func count():
	var n=0
	for i in range(1,6):
		if has("f"+str(i)):n+=1
	return n
func has(k):
	if k=="all":return has("matter") and has("silence") and has("free")
	return k in flags
func allowed(e):
	for cond in e.when:
		if has(cond.trim_prefix("!"))==cond.begins_with("!"):return false
	return true
func place():
	return FIRE if visiting else scene().place
func choices():
	if visiting:return [{"id":"resume","label":"Pokračovat v rozdělaném úkolu"}]
	var out=scene().choices.filter(allowed)
	if place()!=FIRE:out.append({"id":"hint","label":"Vrátit se k ohni pro radu"})
	return out
func _step(id,where,rev):
	if rev!=revision or where!=place():return false
	for e in choices():
		if e.id!=id:continue
		if not visiting:seen[node]=true
		revision+=1
		visiting=id=="hint"
		if id in ["resume","hint"]:return true
		if id=="stop":history.pop_back()
		else:history.append(id)
		for f in e.add:flags[f]=true
		node=e.to
		return true
	return false
func lines():
	if visiting:
		var id="jan.hint."+str(count()+1)
		return [{"id":id,"speaker":"Jan","text":db.hints[count()]}]
	return [] if node in seen else scene().lines
func event(id):
	if id in ["hint","resume"]:return {"target":"npc.jan","place":FIRE,"type":id}
	return db.events.get(node+"/"+str(id),{})
func status(id):
	var n=int(id.substr(1))
	if (n==0 and scene().chapter!="Q0") or (n==6 and has("witness")) or has("f"+str(n)):return "done"
	if id!=scene().chapter:return "locked"
	for e in scene().choices:
		if event(e.id).type=="turnin":return "turnin"
	return "available" if n>0 and n<6 and not has("q"+str(n)) else "active"
func unlocked(q):
	if not q.enabled:return false
	if q.mode=="anytime":return true
	for k in q.after:
		if k.begins_with("Q"):
			if status(k)!="done":return false
		else:
			var prior=side_by_id(k)
			if not prior or steps.get(k,-1)<=prior.steps.size():return false
	return not q.after.is_empty()
func side_by_id(id):
	for q in db.side:
		if q.id==id and q.enabled:return q
	return {}
func side_stage(q):
	return int(steps.get(q.id,-1)) if unlocked(q) else -2
func signature(q):
	var parts=[q.place,q.giver]
	for e in q.steps:parts.append([e.place,e.target])
	return JSON.stringify(parts)
# Only this boundary consumes a live interaction. Replay never emits rewards.
func apply_event(e):
	if e.get("revision")!=revision or not e.get("id") is String:return false
	var id=e.id.get_slice("/",1)
	if e.get("type")=="side":
		var q=side_by_id(e.id.get_slice("/",0))
		if not q:return false
		var n=side_stage(q)
		if n< -1 or n>q.steps.size() or e.id!=q.id+"/"+str(n):return false
		var step=q.steps[n] if n>=0 and n<q.steps.size() else {"target":q.giver,"place":q.place}
		if e.get("target")!=step.target or e.get("place")!=step.place:return false
		steps[q.id]=n+1
		revision+=1
		completed=[q.id] if n==q.steps.size() else []
		return true
	var expected=event(id)
	if not expected or e.id!=node+"/"+id:return false
	for k in ["target","place","type"]:
		if e.get(k)!=expected[k]:return false
	var prev=scene().chapter
	var done=status(prev)=="done"
	if not _step(id,place(),revision):return false
	completed=[prev] if not done and status(prev)=="done" else []
	return true
func snapshot():
	var signatures={}
	for id in steps:signatures[id]=signature(side_by_id(id))
	return {"version":2,"history":history.duplicate(),"visiting":visiting,"paused":"martin.ticho" in seen,"resumed":node in seen,"steps":steps.duplicate(),"signatures":signatures}
func restore(data):
	if not data is Dictionary or (data.get("version")!=1 and data.get("version")!=2) or not data.get("history") is Array or data.history.size()>150 or not data.get("visiting") is bool:return false
	if node!="ohen.intro" or revision>0:return false
	for id in data.history:
		if not id is String or id in ["stop","hint","resume"] or not _step(id,place(),revision):return false
	if data.get("paused")==true and (node=="martin.volba" or "martin.volba" in seen):seen["martin.ticho"]=true
	if data.get("resumed")==true and place()!=FIRE:seen[node]=true
	if data.visiting and not _step("hint",place(),revision):return false
	if data.version==1:return true
	if not data.get("steps") is Dictionary or not data.get("signatures") is Dictionary:return false
	for id in data.steps:
		var q=side_by_id(id)
		var n=data.steps[id]
		if not q or not (n is float or n is int) or int(n)!=n or n<0 or n>q.steps.size()+1 or data.signatures.get(id)!=signature(q):return false
		steps[id]=int(n)
	for id in steps:
		if not unlocked(side_by_id(id)):return false
	return true
