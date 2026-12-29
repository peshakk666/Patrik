extends RefCounted
# Actor and stage state live in memory.jan, never in the recording catalogue.
const ROOT="hlas.jan."
var book=JSON.parse_string(FileAccess.get_file_as_string("res://flames/rozhovory.json"))
var refs=JSON.parse_string(FileAccess.get_file_as_string("res://flames/prameny.json"))
var c
var a
var m={}
var silent=0.
var tick=0.
var prev=Vector2.ZERO
var topic=""
var active=""
func setup(ch):
	c=ch
	a=c.app

func reset(data):
	m=data.get("jan",{})
	if not m is Dictionary:m={}
	for key in ["topics","walks","field","timers","witnesses","talked"]:
		if not m.get(key) is Dictionary:m[key]={}
	if not m.get("log") is Array:m.log=[]
	for k in m.topics.keys():
		if k not in book.topics or not m.topics[k] is String or not m.topics[k].begins_with("kruh."+k+".") or m.topics[k] not in a.voice.lines:m.topics.erase(k)
	for k in m.walks.keys():
		if typeof(m.walks[k]) not in [TYPE_INT,TYPE_FLOAT] or int(m.walks[k]) not in range(4):m.walks.erase(k)
	for k in ["guess","tone","flow","bank"]:
		if k in m.field:
			if typeof(m.field[k]) not in [TYPE_INT,TYPE_FLOAT]:m.field.erase(k)
			else:m.field[k]=clampi(int(m.field[k]),0,2 if k in ["guess","tone"] else 1)
	if m.field.get("help","") not in ["offer","lost","space"]:m.field.erase("help")
	m.version=1
	data.jan=m
	silent=0.
	topic=""
	active=""
	prev=a.point() if is_instance_valid(a.hero) else Vector2.ZERO

func speech(title,id,face="jan",lead=""):
	if lead!="":a.voice.lead=lead
	c.say(title,"",face)
	var line=a.voice.lines[id]
	var body=a.voice.subtitle(line.text,"",id)
	if lead!="" and a.voice.show_text(lead)!=title:a.ui.body_text(c.ui,"Patrik   ·   "+a.voice.show_text(lead),a.ui.silver,17)
	a.ui.body_text(c.ui,body)
	if line.kind in ["výrok","esej"]:
		a.ui.body_text(c.ui,"ELOHIM   /   "+line.kind+"   ·   str. "+str(int(line.page)),a.ui.gold,16)

func word(id):
	var k=ROOT+id
	var role=a.voice.lines[k].name
	speech(role,k,{"Jan":"jan","Patrik":"patrik","Martin":"martin"}.get(role,"spirit"))

func menu():
	if not a.in_village() and not a.rpg.inside() and a.approach():c.option("Zpět k ohni",hub)
	c.option("Rozloučit se",c.close)

func hub():
	c.enabled=true
	a.memory.seen=true
	a.memory.jan=m
	var n=a.byti.s.count()
	c.say("Jan   /   U věčného ohně","","jan")
	a.ui.body_text(c.ui,"Pět plamenů    "+str(n)+" / 5      ·      Čtyři pera    "+str(a.journey.feathers.size())+" / 4",a.ui.gold,16)
	if not a.byti.s.has("witness"):c.option("Pět plamenů bytí    ·    "+a.byti.title(),campaign)
	for i in book.groups.size():c.option(book.groups[i],category.bind(i))
	c.option("Pověz mi některou ze svých myšlenek",leaves)
	c.option("Vzpomínky a výpravy    ·    jít vlastní cestou",walks)
	c.option("Vrátit se k našim rozhovorům",past)
	c.option("Chci s tebou pouze chvíli sedět.",a.meditate)
	c.option("Odejít",c.close)

func leaves():
	c.say("Zápisník u ohně","Výroky a jednotlivé pasáže z esejí v pořadí knihy.","book")
	c.option("Vrátit se",hub)
	for k in refs:
		var r=refs[k]
		c.option(str(int(r.page))+"    /    "+r.theme+"    ·    "+r.kind,leaf.bind(k,""))
	menu()

func leaf(k,back):
	var r=refs[k]
	speech(r.chapter,"list."+k)
	if back!="":c.option("Zpět k otázce",branch.bind(back))
	else:c.option("Další listy",leaves)
	for other in r.related:
		c.option("Souvislost   ·   "+refs[other].theme,leaf.bind(other,back))
	menu()

func category(i):
	c.say(book.groups[i],"","jan")
	for key in book.topics:
		var t=book.topics[key]
		if int(t.group)==i:c.option(("◦   " if m.topics.has(key) else "")+a.voice.show_text(t.ask),begin.bind(key))
	if i==0:c.option("Co jsme si řekli při prvním setkání?",first_questions)
	menu()

func first_questions():
	c.say("Jan   /   Když jsme se potkali","","jan")
	for pair in a.story.questions:c.option(pair[0],a.ui.dialog.bind(pair[1]))
	menu()

func begin(key):
	if not book.topics.has(key):return
	topic=key
	var t=book.topics[key]
	if not m.topics.has(key):m.topics[key]=t.open
	branch(t.open,t.ask)

func branch(id,lead=""):
	var t=book.topics[topic]
	active=id
	if lead!="" and lead!=t.ask:
		m.topics[topic]=id
		m.log.append([topic,lead,id])
		if m.log.size()>80:m.log.pop_front()
	speech(t.title,id,"jan",lead)
	if id==t.open and t.get("spoken",false):
		var extract="list."+t.ref
		a.ui.body_text(c.ui,"„"+refs[t.ref].text+"“    ·    ELOHIM, s. "+str(int(refs[t.ref].page)),a.ui.gold,18)
		a.voice.enqueue(extract)
	for pair in t.edges.get(id,[]):
		c.option(a.voice.show_text(pair[0]),branch.bind(pair[1],pair[0]))
	if id!=t.open:
		c.option("Ještě k původní otázce",branch.bind(t.open))
	c.option("Z Janova zápisníku    ·    "+refs[t.ref].theme,leaf.bind(t.ref,id))
	c.option("Mlčet a poslouchat oheň",a.meditate)
	c.option("Jiná otázka",category.bind(int(t.group)))
	menu()

func revisit(key):
	topic=key
	var id=m.topics[key]
	if not a.voice.lines.has(id):begin(key);return
	var t=book.topics[key]
	branch(id,a.voice.lines[id].previous if id!=t.open else t.ask)

func past():
	c.say("Co mezi námi zůstalo","Na této cestě ses dotkl "+str(m.topics.size())+" témat. Vyber poslední odpověď, ke které se chceš vrátit.","book")
	if m.topics.has("zivy") and a.byti.s.count()>=2:c.option("Po čem bys to dneska poznal?",alive)
	for i in a.journey.feathers.size():
		c.option(a.journey.route.quests[i].name,feather.bind(i))
	for k in m.topics:
		if k in book.topics:
			var id=m.topics[k]
			var tag=a.voice.lines.get(id,{}).get("previous","")
			c.option(book.topics[k].title+"    /    "+a.voice.show_text(tag),revisit.bind(k))
	menu()

func feather(i):
	var id="pero."+str(i)
	speech("Patrik   /   "+a.journey.route.quests[i].name,id+".result"+str(int(a.journey.feathers[i])),"patrik")
	c.option("Co mi řekl Strážce?",func():
		speech("Strážce úsvitu",id+".answer"+str(int(a.journey.feathers[i])),"rooster")
		c.option("A co na to říkáš ty, Jane?",song_reply.bind(i))
		menu())
	menu()

func song_reply(i):
	if i<0 or i>=a.journey.feathers.size():return
	var ending_id=str(i)+str(int(a.journey.feathers[i]))
	speech("Jan   /   "+a.journey.route.quests[i].name,ROOT+"j"+ending_id,"jan",ROOT+"p"+ending_id)
	c.option("Ještě se na něco zeptám",begin.bind(["svoboda","zivy","laska","prazdno"][i]))
	c.option("Další vzpomínky",past)
	menu()

func alive():
	word("alive")
	for suffix in ["A","B"]:
		c.option(a.voice.show_text(ROOT+"alive"+suffix),alive_reply.bind(suffix))
	menu()
func alive_reply(suffix):
	m.today=suffix
	speech("Jan   /   Podruhé",ROOT+"aliveR"+suffix,"jan",ROOT+"alive"+suffix)
	c.option("Původní odpověď",revisit.bind("zivy"))
	menu()

func greet():
	var sky=int(a.options.atmosphere)
	var possible=["return"]
	if sky==0:possible.append("dawn")
	if sky in [4,6]:possible.append("night")
	if a.memory.rain:possible.append("rain")
	if m.topics.has("hvezdy") and sky in [3,4,6]:possible.append("sky")
	if m.topics.size()>=4:possible.append("trust")
	if a.byti.s.has("sticks"):possible.append("martin")
	if a.journey.feathers.size()==4:possible.append("feathers")
	if a.byti.s.has("rain"):possible.append("rain")
	if m.field.get("repair",false):possible.append("repaired")
	if a.memory.time-m.get("away",a.memory.time)>180.:possible.append("away")
	if m.get("quiet",false):possible.append("silence")
	var fresh=possible.filter(func(k):return not m.talked.has(k))
	var k=fresh.back() if fresh else possible.pick_random()
	if k=="silence":m.quiet=false
	m.talked[k]=true
	m.away=a.memory.time
	word(k)
	if m.topics.has("zivy") and a.byti.s.count()>=2 and not m.has("today"):c.option("Vrátit se k otázce života",alive)
	c.option("Sednout si k rozhovoru",hub)
	c.option("Pět plamenů",campaign)
	c.option("Zůstat chvíli potichu",a.meditate)
	c.option("Odejít",c.close)

func campaign():
	a.byti.advise()

func walks():
	c.say("Sedm výprav","Jsou dobrovolné. Všímej si, co se mění cestou. Pro rozhovor o návratu navštiv Jana.","book")
	for row in book.walks:
		var i=int(m.walks.get(row[0],0))
		c.option(["◇   ","◐   ","◆   ","✓   "][i]+row[1],walk.bind(row))
	menu()

func walk(row):
	var k=row[0]
	var state=int(m.walks.get(k,0))
	if state>=2 and not a.in_village() and a.approach():
		m.walks[k]=3
		speech(row[1],"cesta."+k)
		c.option("Odpovídající list",leaf.bind(row[2],""))
	else:
		c.say(row[1],row[3] if state<2 else "Vrať se k Janovi na Trosky.","book")
		if state==0:c.option("Vydat se na výpravu",start_walk.bind(k))
	c.option("Všechny výpravy",walks)
	c.option("Zavřít",c.close)

func start_walk(k):
	m.walks[k]=1
	if k=="hora":
		a.tracker.select_goal("")
		m.foot=false
	if k=="velikost":
		m.close=false
		m.far=false
	c.close()
func done(k):
	if m.walks.get(k)==1:
		m.walks[k]=2
		for row in book.walks:
			if row[0]==k:a.ui.note(row[1]+"    ·    zpět k Janovi")
func advance(dt):
	if a.title or a.rpg.inside() or a.editing:return
	if a.ui.section=="rest":
		silent+=dt
		if silent>=5.:m.quiet=true
		if a.memory.awareness>0 and silent>=4.:done("svetlo")
	else:silent=0.
	if a.ui.section!="play":return
	tick+=dt
	if tick<.25:return
	var elapsed=minf(tick,.6)
	tick=0.
	var p=a.point()
	if a.in_village():
		if m.walks.get("divadlo")==1:
			var sim=a.village.residents
			for id in sim.actors:
				if not id.begins_with("duch-"):continue
				if sim.actors[id].position.distance_to(a.village.player.position)<13.:
					m.timers[id]=m.timers.get(id,0.)+elapsed
					if m.timers[id]>3.:m.witnesses[id]=true
			if m.witnesses.size()>=2:done("divadlo")
	else:
		if p.length()<9.:
			if a.zoom<9.:m.close=true
			if a.zoom>18.:m.far=true
			if m.get("close",false) and m.get("far",false):done("velikost")
		if prev.distance_to(p)>5. or a.wild.riding():m.foot=false
		elif p.distance_to(Vector2(-19,1))<2.:m.foot=true
		elif p.distance_to(Vector2(-19,8))<1.6 and m.get("foot",false):done("hora")
	prev=p
	if m.get("ritual6",false) and m.get("ritual8",false):done("pamet")
	if a.byti.s.has("light") and a.byti.s.has("past"):done("zidle")
	if m.field.has("repair"):done("zrcadlo")
