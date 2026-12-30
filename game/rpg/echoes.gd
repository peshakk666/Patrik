extends RefCounted
# Optional encounters live on the same ledger as inventory and player-created stories.
var r
var w
var ch
func setup(core):
	r=core
	w=r.app
	ch=r.ch

func can_offer():
	return w.byti.record.get("cadence",false)

func away():
	return r.phase("lastbeat") in [1,2] and not w.in_village() and not r.inside() and w.wild.at().distance_to(w.wild.PLACES[31][3])<64.

func musician():
	var actor=ch.active_nodes.get("martin")
	if w.in_village() or r.inside() or not is_instance_valid(actor):return
	var p=w.wild.PLACES[31][3]+Vector2(-2,1.1) if away() else ch.MARTIN
	if w.flat(actor.position).distance_to(p)>.01:actor.position=ch.ground(p)

func permits(id,action):
	if w.wild.riding() or r.inside():return false
	if id=="returnflow":
		match action:
			"accept":return w.wild.within(32) and "32-2" in w.wild.state.meetings
			"find":return on_site() and (not roots() or float(r.data.choices.get("escort",0))>=1.)
			"tell":return w.byti.near(w.byti.CAMP)
		return false
	if id=="spring":
		return w.wild.within(2 if action=="draw" else 0)
	if action=="accept":return can_offer() and w.byti.near("npc.martin")
	return w.wild.within(31) and away()

func prompt(i):
	if i==0 and not r.phase("spring"):return "?   Jabloň dvou ocasů"
	if i==31 and away():return "Martin    ·    "+("Zakokrhej   ["+w.keys.key("crow")+"]" if r.phase("lastbeat")==1 else "Poslední doba")
	return w.wild.PLACES[i][0]

func line(key):
	var id="kraj."+key
	var row=w.voice.lines[id]
	ch.say(row.name,"",row.actor if row.actor in ["jan","martin"] else "spirit")
	w.ui.body_text(ch.ui,w.voice.subtitle("","",id))

func options(i):
	var n=r.phase("spring")
	if i==0:
		if n==0:
			ch.option("?   Přijmout úkol   ·   Žízeň kořenů",accept_spring)
			ch.option("Vrátím se později.",ch.close)
		elif n in [1,2]:
			if n==2 and r.count_item("fox_drop"):
				ch.option("Zalít kořeny    ·    jediná kapka pro strom",water.bind("roots"))
				if r.data.choices.get("channel",false):ch.option("Uvolnit stroužku   ·   napajedlo pro zvířata",water.bind("stream"))
			else:ch.option("Kde je voda?",spring_hint)
			if not r.data.choices.get("channel",false):ch.option("Odhrnout listí mezi kořeny",inspect)
	if i==31 and away():
		if r.phase("lastbeat")==1:ch.option("Jak začneme?",directions)
		else:ch.option("Poslechnout si takt a odpovědět",demo)

func accept_spring():
	if r.event("spring","accept"):spring_hint()

func spring_hint():
	ch.say("Žízeň kořenů","Sleduj liščí stopy dvacet metrů na jih. Ve studánce poznáš správnou kapku podle kohouta, který tě předběhne. Přines ji zpět ke stromu.","book")
	ch.option("Sledovat",r.focus.bind("spring",0))
	ch.option("Zavřít",ch.close)

func dig():
	if not w.wild.within(0) or r.phase("spring") not in [1,2] or r.data.choices.get("channel",false):return false
	r.data.choices.channel=true
	w.ui.note("Pod listím vede stroužka k napajedlu. U jabloně se můžeš rozhodnout.")
	return true

func inspect():
	if not dig():return
	ch.say("Pod kořeny","Kousek pod listím je suché koryto. Kapka může probudit strom, nebo vymýt nános hlíny a otevřít vodě cestu k napajedlu.","book")
	ch.option("Zpět k jabloni",w.wild.interact.bind(0))
	ch.option("Rozhodnout se později",ch.close)

func draw():
	if r.count_item("fox_drop") or not w.wild.within(2):return false
	if r.phase("spring")!=2 and not r.event("spring","draw"):return false
	return r.gain("fox_drop",1)

func water(choice):
	if choice not in ["roots","stream"] or (choice=="stream" and not r.data.choices.get("channel",false)):return
	if not r.event("spring","give"):return
	r.data.choices.spring=choice
	w.wild.mark(0)
	w.wild.note(3 if choice=="roots" else 1)
	if w.wild.active.has(0):w.wild.active[0].refresh()
	ch.say("Žízeň kořenů",outcome()+"\n\nDo brašny   ·   Zrnko rána","book")
	ch.option("Zpět na cestu",ch.close)

func outcome():
	return "Voda vyplavila špunt z hlíny. U napajedla přibyly otisky dvou párů tlapek." if r.data.choices.get("spring")=="stream" else "Zalil jsem kořeny. Mezi novými lístky se houpe jediné zlaté jablko."

func jan():
	if r.phase("spring")!=3 or not w.byti.near(w.byti.CAMP):return
	line("jan."+r.data.choices.get("spring","roots"))
	ch.option("Chvíli o tom přemýšlet",ch.close)

func invite():
	if not can_offer() or not w.byti.near("npc.martin") or r.phase("lastbeat"):return
	line("martin.invite")
	ch.option("?   Přijmout úkol   ·   Martin a poslední doba",accept_lute)
	ch.option("Dneska si dám od hudby pauzu.",ch.close)

func accept_lute():
	if r.event("lastbeat","accept"):directions()

func directions():
	line("martin.wind")
	w.ui.body_text(ch.ui,"U loutny zakokrhej   ["+w.keys.key("crow")+"]. Pak oslov Martina.")
	ch.option("Sledovat loutnu",r.focus.bind("lastbeat",0))
	ch.option("Na cestu",ch.close)

func call_lute():
	if not r.event("lastbeat","call"):return
	w.ui.note("Martin zvedá paličky. Oslov ho u loutny.")
	# Let the crow finish first. An interrupted performance remains replayable.
	w.get_tree().create_timer(1.86).timeout.connect(answer,CONNECT_ONE_SHOT)

func answer():
	if is_instance_valid(w) and w.ui.section=="play" and w.wild.within(31) and r.phase("lastbeat")==2:demo()

func demo(missed=false):
	if not w.wild.within(31) or r.phase("lastbeat")!=2:return
	line("martin.miss" if missed else "martin.drum")
	var strip=w.ui.label(ch.ui,"",18,w.ui.gold)
	w.byti.pulse.start("lute",strip,w.options.effects,w.voice)
	w.ui.body_text(ch.ui,"Buben    ·    RÁZ   dva   tři     RÁZ   dva   …     /     Dva stejné takty.")
	ch.option("Doplnit šestý úder zobákem",demo.bind(true))
	ch.option("Šestou dobu nechat větru",finish)
	ch.option("Zopakovat ukázku",demo)
	ch.option("Teď odejít",ch.close)

func finish():
	if not r.event("lastbeat","pause"):return
	w.byti.pulse.stop()
	w.wild.mark(31)
	w.wild.note(2)
	line("martin.last")
	w.ui.body_text(ch.ui,"Poznání   ·   Poslední doba       /       Do brašny   ·   "+r.items.echo.name)
	ch.option("Rozloučit se",ch.close)

# Both routes share one quest and one turn-in. The glade owns all transient art.
func roots():
	return r.data.choices.get("spring")=="roots"

func destination():
	return w.wild.PLACES[32][3]+(Vector2(14,11) if roots() else Vector2(-13,10))

func instruction(k):
	if k==1 and not roots():return "Sleduj mokré stopy a vytáhni Necachovu botu z bláta"
	return r.defs.returnflow.steps[k][1]

func on_site():
	return not w.in_village() and not r.inside() and not w.wild.riding() and w.wild.active.has(32) and w.wild.at().distance_to(destination())<3.

func necach():
	if r.phase("spring")!=3:return
	if not r.phase("returnflow"):
		ch.option("?   Cestou zpátky    ·    "+("Doprovodím tě s roubem." if roots() else "Po té botě se podívám."),depart)
	elif r.phase("returnflow")<3:
		ch.option("Sledovat    ·    Cestou zpátky",r.focus.bind("returnflow",0))

func depart():
	if not r.event("returnflow","accept"):return
	w.wild.active[32].refresh()
	ch.say("Cestou zpátky",("Jihovýchodně od kruhu zbývají ze starého sadu tři pahýly. Necach se drží vedle tebe. Když se rozdělíte, počká na svahu." if roots() else "Od kruhu se k jihozápadu táhne řada mokrých šlápot. Po pár krocích má každá druhá místo podrážky pět prstů."),"book")
	ch.option("Sledovat výpravu",r.focus.bind("returnflow",0))
	ch.option("Vyrazit bez změny cíle",ch.close)

func find():
	if not r.event("returnflow","find"):
		if on_site() and roots():w.ui.note("Počkej na Necacha. Pokud zůstal pozadu, vrať se k němu.")
		return
	w.wild.active[32].refresh()
	w.wild.note(2)
	ch.say("Cestou zpátky",("Pod kůrou staré plané jabloně je pořád zeleno. Necach zasune roub do zářezu a ováže jej pruhem látky. Zkus se sem někdy vrátit." if roots() else "V botě se mrská pulec. Vyliješ ho do vody a podáš botu Necachovi. Zpátky ke kruhu vedou dvě řady stejných otisků.")+"\n\nU ohně na Troskách čeká Jan.","book")
	ch.option("Zpět na cestu",ch.close)

func tell():
	if not r.event("returnflow","tell"):return
	line("jan.back")
	ch.option("Na pahýlech už rašily pupeny. I na těch dvou bez roubu." if roots() else "Že mi celou cestu chybí ten jeden bosý otisk.",reflect)
	ch.option("Ještě si to nechám pro sebe.",ch.close)

func reflect():
	line("jan.shoot" if roots() else "jan.boot")
	ch.option("Chvíli posedět",ch.close)
