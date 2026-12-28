extends RefCounted
const Plate=preload("res://flames/vyjev.gd")
var c
var a
var m={}
var f
var marks={}
func setup(ch):
	c=ch
	a=c.app
	f=a.forge
func plate(i):
	var drawing=Plate.new()
	drawing.scene=i
	drawing.state=m if i<5 else c.fire.m
	c.ui.add_child(drawing)
	return drawing
func next_step():
	var i=c.s.history.size()
	if i>=5 or c.s.item=="":return
	var n=c.s.evidence.size()
	if n<c.s.STEPS[i].size():c.s.observe(c.s.STEPS[i][n])
	show_site()
func show_site():
	var s=c.s
	var i=s.history.size()
	if i>=5 or not s.active or s.chosen>=0:return
	var t=s.current()
	if s.item=="":
		c.say(t.item.name,t.item.find,"book")
		c.option("Vzít   ·   "+t.item.name,func():
			if s.take(t.item.id):show_site())
	elif s.evidence.size()==s.STEPS[i].size():
		c.say(t.title,t.scene,"book")
		plate(i)
		for j in 2:c.option(t.choices[j].action,decide.bind(j))
	else:
		match i:
			0:pond()
			1:listen()
			2:bench()
			3:orchard()
			4:stars()
	c.option("Odejít",c.close)
func pond():
	if not m.has("guess"):
		c.say("Třetí věž","Než zvedneš hledítko, co čekáš za dvěma věžemi?","book")
		for i in 3:c.option(["Další věž","Pouhý odlesk","Zatím nic nevím"][i],put.bind("guess",i))
		return
	if c.s.evidence.is_empty():
		c.fire.word("binah")
		plate(0)
		c.option("Přiložit hledítko a přejít na druhý břeh",func():
			m.bank=1
			next_step())
	else:
		c.fire.word("chochma")
		plate(0)
		c.option("Změnit břeh",put.bind("bank",1-int(m.get("bank",1))))
		c.option("Odkrýt lucernu" if m.get("dark",false) else "Zakrýt lucernu křídlem",func():
			m.tested=true
			put("dark",not m.get("dark",false)))
		if m.get("tested"):c.option("Zapsat, která světla zmizela",next_step)
func put(k,v):
	m[k]=v
	show_site()
func beat(index,pitch=1.):
	var player=AudioStreamPlayer.new()
	c.add_child(player)
	player.stream=load("res://pilgrimage/note.wav" if index<0 else "res://wild/string"+str(index)+".wav")
	player.pitch_scale=pitch
	player.volume_db=linear_to_db(maxf(.0001,a.options.effects*.45))
	player.finished.connect(player.queue_free)
	player.play()
func listen():
	c.fire.word("doubt")
	plate(1)
	if c.s.evidence.is_empty():
		c.option("Rozezvučet olivín    ·    spodní tón",tone.bind(0))
	else:
		c.option("Rozezvučet křišťál    ·    vyšší tón",tone.bind(1))
		c.option("Rozezvučet ametyst    ·    nejvyšší tón",tone.bind(2))
		if int(m.get("tone",0))>0:
			c.option("Nechat ladičku doznít a poslouchat vítr",quiet_test)
func tone(index):
	m.tone=index
	if index==0:next_step()
	else:show_site()
	var pitch=[.75,1.,1.25][index]
	var panel=c.ui
	beat(-1,pitch)
	await c.get_tree().create_timer(.47).timeout
	if is_instance_valid(panel) and c.ui==panel and panel.is_inside_tree():beat(-1,pitch)
func quiet_test():
	c.say("Hlas, který se vrací","Z otvoru ve skále táhne. Za chvíli ucítíš vzduch na hřebínku.","book")
	plate(1)
	var panel=c.ui
	c.option("Přerušit poslech",c.close)
	for j in 3:
		await c.get_tree().create_timer(1.05 if j==0 else .44).timeout
		if not is_instance_valid(panel) or c.ui!=panel or not panel.is_inside_tree():return
		beat(0,.66)
		a.ui.body_text(panel,"•    ".repeat(j+1),a.ui.gold,14)
	m.heard=true
	c.option("Porovnat s ozvěnou",next_step)
func bench():
	if not m.has("help"):
		c.fire.word("page")
		plate(2)
		for id in ["offer","lost"]:
			c.option(a.voice.show_text("hlas.jan."+id),put.bind("help",id))
		c.option("Nechat ji psát a ustoupit ze světla",put.bind("help","space"))
		return
	c.fire.word("space" if m.get("stepback",false) else {"offer":"refuse","lost":"lostR","space":"space"}[m.help])
	plate(2)
	if m.help=="offer" and not m.get("stepback",false):
		c.option("Nechat jí dopis a o krok ustoupit",put.bind("stepback",true))
	else:
		c.option("Chvíli mlčet a naslouchat",wait_at_bench)
func wait_at_bench():
	c.say("Ticho druhého","Hrot tužky se zarazí. Po řádku couvá malíček.","book")
	plate(2)
	c.option("Nechat jí prostor a přijít jindy",c.close)
	var panel=c.ui
	await c.get_tree().create_timer(3.2).timeout
	if not is_instance_valid(panel) or c.ui!=panel or not panel.is_inside_tree():return
	c.fire.word("letter")
	c.option("Počkat na její gesto",next_step)
	c.option("Zavřít",c.close)
func orchard():
	if c.s.evidence.is_empty():
		c.fire.word("mal")
		plate(3)
		c.option("Uvolnit dubový klín a počkat na déšť",func():
			m.rain=true
			next_step())
	else:
		c.fire.word("nec")
		plate(3)
		c.option("Zkusit rozdělit proud",put.bind("flow",0))
		c.option("Přeměřit strouhu pro lávku",put.bind("flow",1))
		if m.has("flow"):c.option("Prohlédnout obě řešení a rozhodnout",next_step)
func stars():
	if not m.get("stars",false):
		c.fire.word("jes")
		plate(4)
		c.option("Zvednout hlavu ke hvězdám",func():
			m.stars=true
			a.options.atmosphere=6
			a.env.apply(a.options)
			a.yaw=.9
			a.elevation_angle=.36
			a.zoom=15.
			a.follow(1.)
			c.close()
			a.ui.note("Chvíle pod hvězdami   ·   C u polena, až budeš chtít pokračovat."))
		return
	c.say("Čtyři stopy v popelu","Když zavřeš oči, vracejí se čtyři okamžiky.","book")
	for j in 4:
		var h=c.s.history[j]
		a.ui.body_text(c.ui,c.s.book.trials[j].choices[h.choice].effect,a.ui.silver,17)
	if m.has("repair"):a.ui.body_text(c.ui,"Od té doby ses do sadu vrátil a pomohl s opravou.",a.ui.gold,17)
	c.option("Sedět chvíli beze slov",func():a.meditate())
	c.option("Otočit poleno a podívat se na značku",next_step)

func memory_line(i):
	match i:
		0:
			if m.has("guess"):return ["Čekal jsi věž ještě před prvním pohledem.","Čekal jsi odlesk. Možná právě proto sis tak rychle všiml lampy.","Nechal jsi první list prázdný."][int(m.guess)]+" Když jsi zastínil lucernu, obě kamenné věže zůstaly."
		1:
			if m.has("tone"):return "Po olivínu jsi zvolil "+("křišťál." if int(m.tone)==1 else "ametyst.")+" Výška se změnila. Tři údery přišly, až když jsi přestal hrát."
		2:return {"offer":"Chtěl jsi jí podržet dopis. Po odmítnutí jsi ustoupil.","lost":"Přiznal jsi, že nevíš, jak jí pomoci. Pak se odvážila přiznat totéž.","space":"Uvolnil jsi jí světlo ještě před první prosbou."}.get(m.get("help",""),"")
		3:
			return "Náhon je otevřený. Po čtvrtém plameni se můžeš vrátit za Malchut."
		4:
			if c.s.history.size()>=4:return "První zápis u vody   ·   "+c.s.history[0].answer
	return ""
func decide(k):
	var i=c.s.history.size()
	var t=c.s.current()
	var res=c.s.decide(k)
	if not res:return
	if i==3:m.flow=k
	rebuild()
	c.say(t.title,res.effect,"book")
	plate(i)
	c.option("Vrátit se k ohni",c.close)
	c.option("Deník",a.tracker.journal)
func repair():
	if c.s.history.size()<4:return
	var k=c.s.history[3].choice
	if m.has("repair"):
		c.fire.word("fix"+str(k))
	else:
		c.say("Zahrada bez plotu",["Hliněné vědro u poslední řady je prázdné. Malchut si ovazuje rozedřené prsty.","První prkno se po bouři viklá. Necach nechal u břehu misku a hledá bezpečný brod."][k],"book")
		plate(3)
		c.option(["Donést vodu a domluvit střídání","Podepřít prkna příčným svlakem"][k],func():
			m.repair=true
			rebuild()
			repair())
	c.option("Zavřít",c.close)

func rebuild():
	for x in marks.values():
		if is_instance_valid(x):x.free()
	marks.clear()
	for i in 5:
		if a.in_village()!=(i in [0,2,3]):continue
		var k=c.s.history[i].choice if c.s.history.size()>i else (c.s.chosen if c.s.history.size()==i else -1)
		if k<0:continue
		var n=f.group(c,c.ground(c.SPOTS[i]))
		marks[i]=n
		var blue=f.mat("73dbdb",.65)
		var gold=f.mat("f3bb6c",1.3)
		match i:
			0:
				for j in k+1:
					f.box(n,Vector3(-.25+j*.52,.31,-.23),Vector3(.46,.036,.34),f.mat("eed399")).rotation.y=.15*j
					f.ring(n,Vector3(-.25+j*.52,.34,-.23),.097,.013,blue)
			1:
				for j in 3:f.ball(n,Vector3(-.6+j*.61,.32,-.53),Vector3(.17,.61 if k==1 else .27,.17),gold if k else blue)
			2:
				for j in 4:f.ball(n,Vector3(-1.+j*.22,.09,.28 if k==0 else .4+j*.21),Vector3(.10,.09,.12),blue if k else gold)
			3:
				if k==1:
					for j in 6:f.box(n,Vector3(-.61,.39,-2.16+j*.252),Vector3(1.,.07,.23),f.pbr("bark"))
					if m.has("repair"):f.box(n,Vector3(-.96,.43,-1.5),Vector3(.11,.07,1.6),gold)
				else:
					for j in 4:f.ball(n,Vector3(-.9+j*.17,.09,.22*j),Vector3(.17,.03,.35),blue)
					if m.has("repair"):
						for j in 4:f.ball(n,Vector3(-.9+j*.19,.28,.84),Vector3(.21,.36,.19),f.mat("61bd72"))
			4:
				if k==0:f.light(n,Vector3(4.,2.,0.),"ffbd76",2.,7.)
				else:
					for j in 5:f.ring(n,Vector3(4.+j*.34,.11,.44),.13,.02,blue)
