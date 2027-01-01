extends RefCounted
# Project several existing quest ledgers into read-only entries. Never advance progress here.
const GROUPS=["Všechny aktivní","Hlavní příběh","Jan · Pět plamenů","Svatý kohout","Martin · Ozvěny skal","Vedlejší úkoly","Dokončené","Nesplněné"]
const STATES={"active":"Na cestě","turnin":"K odevzdání","done":"Dokončeno","failed":"Nesplněno"}
var w
var b
var rows=[]
func row(id,title,giver,group,state,desc,goal,route="",target="",reward=""):
	var q={"id":id,"title":title,"giver":giver,"group":group,"state":state,"desc":desc,"goal":goal,"route":route,"target":target,"reward":reward,"items":[],"steps":[],"talk":[],"area":"","actions":Callable()}
	rows.append(q)
	return q
func collect(owner):
	w=owner
	b=w.byti
	var s=b.s
	rows.clear()
	var history=preload("res://byti/state.gd").new()
	var past={}
	for action in s.history:
		var sc=history.scene()
		var id=sc.chapter
		if not past.has(id):past[id]={"talk":[],"steps":[]}
		for line in sc.lines:
			if line.speaker not in ["Režie","Deník"]:past[id].talk.append(line.speaker+"    /    "+w.voice.show_text(line.id))
		for e in sc.choices:
			if e.id==action and not e.label in past[id].steps:past[id].steps.append(e.label)
		history._step(action,history.place(),history.revision)
	for chapter in s.db.main:
		var id=chapter.id
		var state=s.status(id)
		if state not in STATES:continue
		if id=="Q0" and not "go" in s.history:continue
		var complete=state=="done"
		var index=int(id.substr(1))
		var goal=s.db.objects[b.target()].label if not complete else "Pouť touto kapitolou skončila."
		var entry=row(id,chapter.title,"Jan   /   Martin" if index==2 else "Jan",2,state,s.db.scenes[chapter.start].goal,goal,"flames",b.target() if not complete else "",b.GIFTS[index-1] if complete and index in range(1,6) else "")
		if not complete:
			entry.desc=s.scene().goal
			entry.actions=b.chapter_page
			entry.area={"obec":"Žernov a Sýkořice","hrad":"Trosky a skalní město","cave":"Platónův kurník"}[s.db.objects[b.target()].zone]
		if past.has(id):
			entry.talk=past[id].talk
			entry.steps=past[id].steps
		for prop in [{}, {"scope":1},{"sticks":1},{"letter":1},{"pip":1},{"pip":1},{}][index]:
			if w.rpg.count_item(prop)>0:entry.items.append(w.rpg.items[prop].name)
	var j=w.journey
	for i in j.feathers.size()+int(j.phase>0 and j.feathers.size()<4):
		var d=j.route.quests[i]
		var complete=i<j.feathers.size()
		var e=row("P"+str(i),d.name,"Svatý kohout",3,"done" if complete else "turnin" if j.phase==2 else "active",d.probe,"Pero získáno" if complete else d.place if j.phase==1 else "Vrať se ke Strážci úsvitu","feathers","",""+w.veil.BONUS[i] if complete else "")
		e.area=d.place
		e.talk=[d.scene] if complete or j.phase==2 else [d.probe]
	for q in s.db.side:
		var step=b.side_state(q)
		if not q.enabled or step<0:continue
		var id=b.side_key(q)
		var e=row(q.id,q.name,s.db.objects[q.giver].label,5,"done" if step>q.steps.size() else "turnin" if step==q.steps.size() else "active",q.get("description",q.name),s.db.objects[id].label,"pin",q.id)
		e.actions=b.side_page.bind(q)
		for n in mini(step,q.steps.size()):e.steps.append(s.db.objects[q.steps[n].target].label)
	for id in w.rpg.defs:
		var n=w.rpg.phase(id)
		if n==0:continue
		var d=w.rpg.defs[id]
		var e=row("r."+id,d.name,"Martin" if id=="lastbeat" else "Jabloň dvou ocasů" if id=="spring" else "Necach" if id=="returnflow" else "Krajina",4 if id=="lastbeat" else 5,"failed" if n<0 else "done" if n>=d.steps.size() else "turnin" if n==d.steps.size()-1 else "active",d.get("story",d.name),w.rpg.goal(id)[1],"quest",id)
		if id in w.rpg.paths.ids:
			e.area=w.wild.PLACES[int(d.steps[0][2])][1]
			if n>=2:e.steps.append(d.finding)
			if n==3:e.steps.append(d.endings[w.rpg.data.choices.get(id,"a")][1])
		if id=="spring":
			e.area="Sýkořice"
			if w.rpg.count_item("fox_drop"):e.items.append(w.rpg.items.fox_drop.name)
			if n==3:e.steps.append(w.rpg.echoes.outcome())
		if id in ["lastbeat","returnflow"]:e.area="Pod Troskami"
		if n>=d.steps.size():e.reward=", ".join(d.reward.keys().map(func(k):return w.rpg.items[k].name))
		e.actions=w.rpg.journal.bind(id)
		for i in clampi(n,0,d.steps.size()):e.steps.append(w.rpg.echoes.instruction(i) if id=="returnflow" else d.steps[i][1])
	for walk in w.chapter.fire.book.walks:
		var step=int(w.chapter.fire.m.walks.get(walk[0],0))
		if step<=0:continue
		var e=row("walk."+walk[0],walk[1],"Jan",5,"done" if step==3 else "active",str(walk[2]),"Otevři záznam výpravy")
		e.actions=w.chapter.fire.walk.bind(walk)
	if w.in_village():
		var sim=w.village.residents
		for id in sim.quests:
			var q=sim.quests[id]
			if id not in sim.people or q.stage not in ["active","return","done","failed"]:continue
			var e=row("npc."+id,q.name,sim.full(sim.people[id]),5,"turnin" if q.stage=="return" else q.stage,q.name,w.rpg.resident_goal(id)[1] if q.stage in ["active","return"] else "Uzavřeno","resident",id)
			e.actions=w.rpg.resident_detail.bind(id)
	return rows
func belongs(q,group):
	if q.state=="done":return group==6
	if q.state=="failed":return group==7
	return group==0 or group==q.group or group==1 and q.group==2 or group==4 and q.id=="Q2" or group==5 and q.id=="r.lastbeat"
func tracked(q):
	if not q.route or q.state in ["done","failed"] or w.tracker.focus!=q.route:return false
	match q.route:
		"quest":return q.target==w.rpg.chosen
		"pin":return q.target==b.record.get("pin")
		"resident":return q.target==w.rpg.data.get("resident")
	return true
func route(q):
	if q.route=="quest":return w.rpg.goal(q.target)
	if q.route=="resident":return w.rpg.resident_goal(q.target)
	if q.route=="pin":
		var key=b.side_key(b.s.side_by_id(q.target))
		if b.s.db.objects[key].zone=="cave":key="coop.latch"
		return [q.title,q.goal,b.s.db.objects[key].zone=="obec",b.point(key)]
	return w.tracker.quest(q.route)
func toggle(q):
	if tracked(q):w.tracker.select_goal("");return
	match q.route:
		"quest":w.rpg.chosen=q.target
		"pin":b.record.pin=q.target
		"resident":w.rpg.data.resident=q.target
	w.tracker.select_goal(q.route)
