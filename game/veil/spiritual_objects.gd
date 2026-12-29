extends Node3D
# Addressed in the same local planes as the original story objects.
const PLACES={
	"ashes":["hrad",Vector2(-1.6,.1),1,"Důlek v popelu","V popelu zůstaly dva důlky od bot. Mezi nimi se zvolna objevuje třetí, trojprstý. Patrik si přešlápne. Stopa se ani nehne."],
	"pilgrim":["hrad",Vector2(-11,-9),1,"Návrat","Otisky vedou ven z brány. Teprve když se otočíš, rozeznáš mezi nimi drobnější kroky zpátky."],
	"roots":["hrad",Vector2(-39,-83),1,"Pod kořeny","Kořeny obtékají v zemi malý kulatý předmět. Větví se kolem něj tak úhledně, až připomínají zavřené prsty. Zkus vedle stromu zahrabat."],
	"well":["obec",Vector2(62,-759),1,"Druhý hlas","„Pusť to vědro.“ „Ještě ne. Dole se někdo dívá.“ Chvíli počkáš. Z vody na tebe zamrká kohout. V trávě jižně od studny leží lístek."],
	"lamp":["obec",Vector2(82,-755.47),1,"Světlo pod hladinou","Z jednoho břehu má třetí věž nahoře plamen. Z druhého vidíš větev a na ní provaz od lampy. Že by se věž stavěla pohledem?"],
	"rift":["hrad",Vector2(-63,-97),2,"Šev ve skále","Uprostřed klenby se vrací jen každý druhý úder. Za průrvou táhne vítr. Patrikovi se zdá, že někdo na druhé straně dýchá."],
	"resonance":["hrad",Vector2(-72,-100),2,"Jeden tón navíc","Přilož zobák ke křemeni. Kámen vede zvuk až do olivínu. Zkus zakokrhat a potom poslouchat."],
	"shadow":["cave",Vector2(-1.15,28.),2,"Dvě klece","Když se kolo otáčí, stín mříží sklouzne ze stěny. Druhá klec zůstává na zemi. Tu si tu kdosi vyznačil zrním."],
	"bench":["obec",Vector2(98,-726),3,"Lavička pod lípou","Seděli tu spolu. Jeden se čas od času posunul, aby měl druhý víc místa. Ještě dlouho potom si sedával na samý kraj."],
	"garden":["obec",Vector2(-167,184.5),4,"Kam teče voda","Za prknem je v suché hlíně otisk starého koryta. Stačí o kousek posunout kámen a kousek proudu se do něj zase vrátí."],
	"return":["hrad",Vector2(.02,2.38),5,"Místo pro jednoho","Patrik poznává kámen, na kterém se probudil. Na jeho spodní straně je pořád teplo. Chvíli tam nechá pařát. Když ho zvedne, hřeje ho dál."]
}
const SOUL=[
	"V noci jsem šla s lucernou k vodě. Z druhého břehu mi někdo zamával stejným světlem. Asi jsem mávala sama sobě. Stejně mě to potěšilo.",
	"Na dně jsem viděl měsíc. Skočil jsem po něm. Na břehu mi sestra vyždímala košili a nikomu to neřekla.",
	"Bratr si při práci pískal dva tóny. Třetí jsem měl doplnit já. Od té doby ho hledám ve skalách.",
	"Zkusila jsem jednou neodpovědět ozvěně. Chvíli jsem měla pocit, že nás tam přibylo.",
	"Dopis jsem si přečetla jen jednou. Pak jsem ho nosila v kapse tak dlouho, až mi z něj zbyl obdélníček světlejší látky.",
	"Když už jí nebylo dobře, nosil jsem sem dvě jablka. To druhé dnes dávám na okraj lavičky.",
	"Táta mě učil roubovat. Podvazoval mi přitom i rukáv, protože jsem do všeho strkala lokty.",
	"Poprvé jsem se odvážil jít domů potmě, když jsem poznal cestu podle šumění vody.",
	"Před lety se mi rozbily hodinky. Přišel jsem pozdě na pohřeb. Zůstal jsem u hrobu až do svítání.",
	"Bylo mi sedm. Hlídala jsem jiskru na konci klacku celou cestu domů. Máma mi ten večer poprvé dovolila rozdělat oheň."]
const GOLD="ffda87"
const JADE="78edce"
const LILAC="bf9bfc"
var a
var w
var b
var f
var pool={}
var phase=""
var timer=0.
var clock=0.
var hearth
var light_trails=[]
var last_tone=""

func setup(owner):
	a=owner
	w=a.w
	b=w.byti
	f=w.forge
func clear():
	for item in pool.values():item.free()
	pool.clear()
	if is_instance_valid(hearth):hearth.free()
	light_trails.clear()
	last_tone=""

	phase=""
func location(id):
	var p=PLACES[id][1]
	return w.rpg.cave.at(p.y,p.x) if b.zone()=="cave" else w.chapter.ground(p)
func allowed(id):
	var entry=PLACES[id]
	return entry[0]==b.zone() and b.s.has("f"+str(entry[2]))
func present(id):
	return allowed(id) and (a.visual>.36 or (id=="garden" and a.memory.seen.has(id))) and b.here().distance_to(PLACES[id][1])<2.55
func actions(opts):
	if a.visual<.36 and not a.memory.seen.has("garden"):return
	for id in PLACES:
		if present(id):
			opts.append(["✧    "+PLACES[id][3],examine.bind(id),PLACES[id][1],-1.17])
func examine(id):
	if not present(id):return
	var info=PLACES[id]
	a.memory.seen[id]=true
	var c=w.chapter
	var text=info[4]
	if id=="resonance":
		a.peck()
		a.spirit.chime(location(id),1.5)
		if a.memory.seen.has("quint"):text="Ucho rozlišilo kvintu. Odkud se ale vzal ten krátký, docela lidský nádech?"
	if id=="garden":
		if a.memory.garden.has("bed"):text="Voda se dělí u světlého kamene. Pěšina zůstala suchá. V mělkém rameni se chvěje první zelený lístek."
		elif b.s.has("ration"):text="Po přídělech zůstal ve džbánu sotva doušek. Voda za stavidlem by stačila i na záhon u cesty."
		elif b.s.has("open"):text="Proud už zvedá krajní prkno. Na zablácené pěšině končí stopy bot. Kdo tudy asi chodil?"
		elif b.s.has("council"):text="Podle tří čárek na kameni poznáš, jak vysoko jsme se domluvili pustit vodu. Za horkého dne však v korytě sotva teče."
	if id=="return" and a.meditation>=a.meditate_time():
		a.memory.seen["still"]=true
		text+="\n\nZ chvíle, kterou jsi tu nechal, se ozve voda, zazní ladička a zašustí peří. Potom slyšíš vlastní dech."
	c.say(info[3],text,"spirit")
	if id=="garden" and not a.memory.garden.has("bed"):c.option("Zobákem uvolnit odbočku k záhonu",restore_bed)
	if id=="rift":
		c.option("Přiblížit ucho ke kameni",interpret.bind(true))
		c.option("Zastavit se v průvanu",interpret.bind(false))
	c.option("Zůstat chvíli s tou myšlenkou",c.close)
func interpret(ear):
	a.memory.seen["ear" if ear else "air"]=true
	w.chapter.say("Pod klenbou","V kameni se ozvou dva údery tvého vlastního srdce." if ear else "Pod prachovou krustou se zachvěje pírko. Za chvíli se vrátí stejný závan.","spirit")
	w.chapter.option("Vrátit se",w.chapter.close)
func restore_bed():
	if not b.s.has("f4") or b.zone()!="obec" or b.here().distance_to(b.point("garden.drain"))>=2.55 or a.memory.garden.has("bed"):return
	a.memory.garden.bed=w.memory.time
	w.chapter.close()
	a.peck()
	b.sites.refresh()
	w.ui.note("Odbočkou teče první voda.")
func share(i,v):
	if not b.s.has("f3") or b.here().distance_to(w.chapter.voice_at(i))>=2.35:return
	var c=w.chapter
	if i==4 and not a.memory.souls.has(v.id):
		a.memory.souls[v.id]="space"
		c.say(v.name,"Teď ještě ne. Přijď, až se mi bude chtít znovu sedět na té lavičce.","spirit")
		c.option("Dobře. Můžu ti tu nechat celé místo.",c.close)
		return
	if i==4 and not a.memory.seen.has("bench"):
		c.say(v.name,"Zavrtí hlavou a o kousek se odtáhne.","spirit")
		c.option("Nechat jí prostor",c.close)
		return
	a.memory.souls[v.id]="shared"
	c.say(v.name,SOUL[i],"spirit")
	c.option("Pobýt spolu beze slov",settle.bind(v.id))
	c.option("Poděkovat",c.close)
func settle(id):
	a.memory.souls[id]="quiet"
	w.chapter.close()
	a.meditation=.001
func ghost(group,p,color):
	var node=f.group(group,p)
	var m=StandardMaterial3D.new()
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color=Color(color)
	m.albedo_color.a=.26
	f.ball(node,Vector3.UP*.94,Vector3(.42,.46,.39),m)
	f.show_mesh(node,f.unit_cone,Vector3.UP*.57,Vector3(.98,1.32,.81),m)
	f.ball(node,Vector3(.18,.22,.21),Vector3(.49,.39,.69),m)
	f.ring(node,Vector3.UP*1.29,.21,.012,f.mat(color,.88))
func form(id):
	var node=f.group(self,location(id))
	node.name="Otisk_"+id
	pool[id]=node
	var hue=[GOLD,JADE,LILAC,JADE,GOLD][PLACES[id][2]-1]
	var m=f.mat(hue,1.4)
	if id in ["ashes","bench","shadow","return"]:
		ghost(node,Vector3(-.72,.08,-.28),hue)
		if id!="shadow":ghost(node,Vector3(.89,.08,-.22),JADE)
	if id in ["pilgrim","roots"]:
		for i in 12:
			var p=PLACES[id][1]+Vector2(.33*sin(i*1.8),i*.54-2.8)
			var foot=w.chapter.ground(p)-node.position+Vector3.UP*.058
			f.ball(node,foot,Vector3(.096,.037,.24),m).rotation.y=.34*sin(i*.7)
	if id in ["rift","resonance","well","garden","lamp"]:
		for j in 3:
			var halo=f.ring(node,Vector3.UP*(.5+j*.35),.47-j*.1,.013,m)
			halo.rotation.z=.51*j
			halo.rotation.x=PI*.41
		if id=="rift":
			for i in 11:
				f.ball(node,Vector3(.58*sin(i*.64),.25,-3.+i*.57),Vector3(.11,.11,.31),m)
	if id=="roots" or id=="garden":
		for j in 6:
			var prev=Vector3.ZERO
			for i in 5:
				var p=PLACES[id][1]+Vector2(.4*(i+1),.18*sin(i+j)).rotated(j*1.04)
				var end=w.chapter.ground(p)-node.position+Vector3.UP*.055
				f.stem(node,prev,end,.019,m)
				prev=end
func build_sky():
	hearth=f.group(self)
	for i in 5:
		var tone=f.mat(["e0bb70","75eacf","e9bafa","ff9045","fffae7"][i],1.28)
		var string=f.group(hearth)
		light_trails.append(string)
		var prev=Vector3.UP*1.2
		for j in 18:
			var at=Vector3(.25+.057*j,1.2+.22*j,0).rotated(Vector3.UP,i*TAU/5.+j*.22)
			f.stem(string,prev,at,.01,tone)
			prev=at
		f.ball(string,prev,Vector3(.088,.16,.088),tone)
func _process(dt):
	if w==null:return
	visible=not w.title and not w.editing and not w.loading and b.ready_to_play
	if not visible:return
	if phase!=b.zone():clear();phase=b.zone()
	clock+=dt*a.scale_time() if not a.reduced() else 0.
	timer-=dt
	if timer<=0.:
		timer=.18
		var closest=""
		var dist=6.
		for id in PLACES:
			if not allowed(id):continue
			var d=b.here().distance_to(PLACES[id][1])
			if d<40. and not pool.has(id):form(id)
			if d>52. and pool.has(id):pool[id].free();pool.erase(id)
			if d<dist:dist=d;closest=id
		if a.visual>.45 and closest!="" and closest!=last_tone:
			a.spirit.chime(location(closest),.66+PLACES[closest][2]*.115)
			last_tone=closest
		elif a.visual<.04:last_tone=""
		if b.s.has("f5") and phase=="hrad" and b.here().length()<55 and not is_instance_valid(hearth):build_sky()
		w.ruins.glow.light_color=Color("fff0bc") if b.s.has("f5") else Color("ff8b38")
	for id in pool:
		var node=pool[id]
		node.visible=a.visual>.04 or (id=="resonance" and a.resonance>0.)
		if node.visible:
			var reveal=maxf(a.visual,minf(a.resonance,1.) if id=="resonance" else 0.)
			node.scale=Vector3.ONE*maxf(.015,smoothstep(.04,.77,reveal))
			if id in ["well","resonance","lamp"]:node.rotation.y=clock*.56
	if is_instance_valid(hearth):
		hearth.visible=phase=="hrad" and b.here().length()<55 and w.options.glow
		hearth.rotation.y=clock*.136
		hearth.scale=Vector3.ONE*(.45+.53*a.visual)*w.options.magic
