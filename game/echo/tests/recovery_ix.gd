extends "res://echo/tests/byti.gd"
# Run the complete UI traversal with a save/reload before every interaction.
# Also replay callbacks held by the previous UI after they became stale.
var restores:=0
var interrupts:=0
var in_transit:=false
var lost:=[]
var deferred_actions:=0

func snapshot(label):
	var s=b.s.snapshot()
	var loc=b.zone()
	var pt=b.here()
	var nav=[w.tracker.focus,w.tracker.stopped,b.navigation]
	var target=b.target()
	var bag=w.rpg.data.bag.duplicate()
	var slots=w.rpg.data.slots.duplicate()
	var escort=w.rpg.cave.escort if w.rpg.inside() else 0.
	expect(w.save_path("restore"),"write "+label)
	w.load_path("restore")
	expect(b.s.snapshot()==s and b.target()==target,"exact stage "+label)
	expect(b.zone()==loc and b.here().distance_to(pt)<.65,"position "+label)
	expect([w.tracker.focus,w.tracker.stopped,b.navigation]==nav,"navigation "+label)
	expect(w.rpg.data.bag==bag and w.rpg.data.slots==slots,"bag "+label)
	if escort>0.:
		expect(w.rpg.inside() and absf(escort-w.rpg.cave.escort)<.02,"escort "+label)
	restores+=1
	await physics_frame

func choose():
	if b.s.node=="voda.hlubina" and variant in [6,7]:return "hear" if variant==6 else "watch"
	if b.s.node=="coop.dvere" and variant in [4,6]:return "shortcut" if variant==4 else "listen"
	return super.choose()

func reach():
	var stage=b.s.node
	if b.pending!="":
		deferred_actions+=1
		var previous=w.read_save("pout")
		if previous.get("memory",{}).get("observatory",{}).get("pending","")!=b.pending:
			lost.append([stage,b.pending])
	if stage=="coop.prah" and not in_transit and w.rpg.inside():
		var cav=w.rpg.cave
		for i in 115:
			cav.move(Vector3(0,0,1),1./60.,true)
			cav.refresh(1./60.)
		expect(cav.escort>3. and cav.escort<35.9,"mid-escort")
		await snapshot("walking with Ornithus")
		var halfway=w.rpg.cave.escort
		w.rpg.exit_cave()
		await snapshot("escort suspended")
		expect(not w.rpg.inside() and b.s.node=="coop.prah","return alone")
		await b.travel()
		b.underground()
		expect(w.rpg.inside() and absf(halfway-w.rpg.cave.escort)<.6,"resume on same path")
		# Re-entry places Patrik at the exit before the hen has caught up.
		if not b.hen_present():
			b.use_target()
			expect(w.ui.section=="play" and b.s.node=="coop.prah","wait at the door")
			for i in 120:
				if b.hen_present():break
				w.rpg.cave.refresh(.1)
		expect(b.hen_present(),"escort completed after interruption")
		in_transit=true
	await super.reach()
	if failures:return
	await snapshot(stage)
	expect(b.near(b.target()),"same interaction "+stage)
	if b.pending=="":
		var old=b.s.snapshot()
		b.use_target()
		expect(w.ui.section=="chapter","open "+stage)
		key(KEY_ESCAPE)
		expect(w.ui.section=="play" and b.s.snapshot()==old,"cancel "+stage)
		interrupts+=1

func btn(txt):
	var prev=b.s.snapshot()
	var stamp=b.token
	var rev=b.s.revision
	var object=b.object()
	var chosen=""
	for e in b.s.choices():
		if e.label==txt:chosen=e.id
	var event=b.s.event(chosen).get("type","")
	var threshold=b.s.node in ["coop.dvere","coop.spolu","coop.sama"]
	var before=w.read_save("pout").get("serial") if threshold else null
	var done=super.btn(txt)
	if done and chosen:
		var after=b.s.snapshot()
		if threshold and after.history!=prev.history:
			expect(before!=null and before==w.read_save("pout.bak").get("serial"),"single transition backup")
		b.choose(chosen,stamp,rev,object,event)
		expect(after==b.s.snapshot(),"stale click "+txt)
		if prev.history!=after.history and b.s.has("witness"):
			print("RECOVERY ",restores," snapshots ",interrupts," interrupts ",deferred_actions," pending, lost ",lost," escort ",in_transit)
			expect(lost.is_empty() and in_transit,"autosaves reflect every decision")
	return done

func run():
	if OS.get_environment("VI_ISOLATED")!="yes":quit(2);return
	await super.run()
