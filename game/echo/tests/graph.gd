extends SceneTree
const State=preload("res://byti/state.gd")
var seen={}
var edges={}
var runs=0
var bad=0
func _initialize():
	for node in State.db.scenes:
		for e in State.db.scenes[node].choices:edges[node+"/"+e.id]=true
	walk([])
	if State.new().restore({"version":1,"history":["welcome"],"visiting":false}):bad+=1
	print("GRAPH ",runs," paths, ",seen.size()," scenes, ",edges.size()," edges missed, ",bad," errors.")
	quit(0 if bad==0 and seen.size()==90 and runs==900 and not edges else 1)
func walk(p):
	if p:
		for v in 60:
			if not route(p,v):bad+=1
	for id in ["matter","silence","free"]:
		if not id in p:walk(p+[id])
func submit(s,id,overrides={}):
	var event=s.event(id).duplicate()
	event.id=s.node+"/"+id
	event.revision=s.revision
	event.merge(overrides,true)
	return s.apply_event(event)
func route(order,v):
	var s=State.new()
	var rewards=[]
	var idx=0
	var extra=v%2==1
	for n in 121:
		var k=s.node
		if not seen.has(k):
			var copy=State.new()
			if not copy.restore(s.snapshot()) or copy.node!=k:return false
			if copy.place()!=State.FIRE:
				if not submit(copy,"hint"):return false
				var temp=State.new()
				if not temp.restore(copy.snapshot()) or not submit(temp,"resume") or temp.node!=k or temp.lines():return false
		seen[k]=true
		if s.has("witness"):break
		var ids=s.choices().map(func(e):return e.id)
		ids.erase("hint")
		if not ids:return false
		var id=ids.front()
		if k=="martin.volba":
			if idx<order.size():id=order[idx];idx+=1
			else:id="secret" if "secret" in ids else "after" if "after" in ids else "crack"
		elif k=="martin.ticho" and extra:
			id="stop"
			extra=false
			idx-=1
		elif k in ["voda.hlubina","martin.ticho","martin.hra","martin.navrat","coop.dvere","coop.stin","coop.prah","sad.volba","byti.ticho","byti.volba","elohim.epilog"]:
			id=ids[(v/2 if k=="byti.ticho" else v)%(2 if k=="martin.ticho" else ids.size())]
		if submit(s,id,{"place":"wrong"}) or submit(s,id,{"revision":s.revision-1}):return false
		edges.erase(k+"/"+id)
		if submit(s,id,{"target":"wrong"}) or submit(s,id,{"type":"wrong"}):return false
		if not submit(s,id):return false
		rewards.append_array(s.completed)
		if s.node in s.seen and s.lines():return false
	var copy=State.new()
	runs+=1
	return rewards==["Q0","Q1","Q2","Q3","Q4","Q5","Q6"] and s.has("witness") and s.count()==5 and s.has("checked") and s.has("stay")==s.has("letter") and s.has("dance")==(order.size()==3) and copy.restore(s.snapshot()) and copy.flags==s.flags and not submit(s,"welcome")
