extends RefCounted
const COLORS=["313251","355657","3a375a","67465c","344773","3e5459"]
const TITLES=["Nosič světla","Paměť meze","Hlas ze studny","Stín poutníka","Posel mlhy","Strážce prahu"]
const LINES=[
 "V každém okně se jednou rozsvítí jméno toho, kdo odešel.",
 "V Sýkořicích jsem zasadil jabloň. Když se mi o ní zdá, kvete.",
 "Ve studni pod návsí slyším lidi, kteří se ještě nenarodili.",
 "Potkal jsem tě tady už včera. Měl jsi jiné oči.",
 "Když se mezi domy zvedá mlha, vidím až na Trosky.",
 "Podívej se na práh. Která z těch stop je tvoje?"
]
const MEMORIES=[
 ["Co se děje za těmi okny?", "V kuchyni máma chystá večeři. Až vejdu, bude mi zase devět.", "Zůstanu tu, dokud nedojíš."],
 ["Kdo sbírá jablka ze sadu?", "Vnučka. Těch na nejvyšší větvi se nedotkne. Prý jsou pro mě.", "Jedno ti schovám."],
 ["Co říkají hlasy?", "Ptají se, jestli je tady ještě voda. Co jim mám říct?", "Že se o studnu postaráme."],
 ["Kde jsme se včera potkali?", "U křížku na rozcestí. Ukázal jsi mi cestu domů. Jenomže domů vedly obě.", "Příště půjdeme spolu."],
 ["Co je vidět mezi věžemi?", "Kdysi odtamtud stoupal kouř. Teď ho cítím na rukávech, i když se k ohni nepřiblížím.", "Zeptám se Svědka."],
 ["Kde končí moje stopy?", "U dveří, na které se bojíš zaťukat. Z druhé strany někdo poslouchá.", "Zkusím to ještě jednou."]
]
const CENTRES=[Vector2(69,-727),Vector2(-154.314,212.097)]
const Config=preload("res://npc/population.gd")
static func add(sim,amount):
	var spec=sim.options.duplicate(true)
	spec.seed=int(spec.seed)+1017
	var extra=Config.generate(spec,sim.doors,{},amount,sim.flat(sim.world.player.position),sim.points)
	var exclude={}
	for door in sim.doors.values():exclude[int(door.node)]=true
	var lanes=[]
	for centre in CENTRES:
		var ids=[]
		for k in sim.points.size():
			if exclude.has(k) or sim.graph.get_point_connections(k).size()<2:continue
			var d=sim.points[k].distance_to(centre)
			if d>2.25 and d<340:ids.append(k)
		ids.sort_custom(func(a,b):return sim.points[a].distance_squared_to(centre)<sim.points[b].distance_squared_to(centre))
		lanes.append(ids)
	var keys=extra.keys()
	for i in keys.size():
		var p=extra[keys[i]]
		var key="duch-%04d"%(i+1)
		if sim.people.has(key):continue
		var lane=lanes[i%2]
		if lane.is_empty():continue
		var k=int(i/2)%lane.size()
		var a=lane[k]
		p.id=key
		p.nick=TITLES[i%6]
		p.job="Ozvěna · "+p.nick
		p.description="Duše na cestě mezi domy."
		p.outfit=COLORS[i%6]
		p.friend=p.friend.replace("obyv-","duch-")
		var rel={}
		for r in p.relations:rel[r.replace("obyv-","duch-")]=p.relations[r]
		p.relations=rel
		p.lines={"greeting":{"text":LINES[i%6],"audio":""},"meeting":{"text":LINES[i%6],"audio":""}}
		var memory=MEMORIES[i%MEMORIES.size()]
		p.nodes=[{"key":"ozvena","title":memory[0],"text":memory[1],"affinity":-100,"answers":[{"label":memory[2],"next":""}]}]
		p.lines.goodbye={"text":"Až uslyšíš zvon, vzpomeň si na mě.","audio":""}
		p.schedule_week=[[0,"WANDERING"],[245,"AT_HOME"],[445,"WANDERING"],[820,"READ"],[883,"WANDERING"]] if i%4==0 else [[0,"WANDERING"]]
		p.schedule_rest=p.schedule_week.duplicate(true)
		p.node=a
		p.xy=sim.points[a]
		p.place=""
		p.goal="WANDERING"
		p.dest="@"+str(a)
		p.state="IDLE"
		p.hold=.4+posmod(hash(key),57)*.11
		sim.people[key]=p
