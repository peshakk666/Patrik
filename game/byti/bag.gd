extends RefCounted
const Slot=preload("res://byti/slot.gd")
const Model=preload("res://byti/relic.gd")
var r
var selected=""
var moving=-1
func reconcile():
	var slots=r.data.get("slots",[])
	if not slots is Array or slots.size()>maxi(20,r.items.size()+5):slots=[]
	var found={}
	for i in slots.size():
		var id=slots[i]
		if not id is String or not id in r.items or id in found or r.count_item(id)<=0:slots[i]=""
		else:found[id]=true
	while slots.size()<20 or slots.size()%5!=0:slots.append("")
	for id in r.data.bag:
		if id not in r.items or id in found or r.count_item(id)<=0:continue
		if not "" in slots:slots.append_array(["","","","",""])
		slots[slots.find("")]=id
	r.data.slots=slots
	if not selected in slots or not selected:selected="whistle" if "whistle" in slots else ""
func move_item(i,j):
	var slots=r.data.slots
	if mini(i,j)<0 or maxi(i,j)>=slots.size() or i==j or not slots[i]:return false
	selected=slots[i]
	slots[i]=slots[j]
	slots[j]=selected
	moving=-1
	draw()
	return true
func click(n):
	if moving>=0 and n!=moving:move_item(moving,n);return
	moving=-1
	var id=r.data.slots[n]
	if id:selected=id
	draw()
func toggle():
	moving=r.data.slots.find(selected) if moving==-1 else -1
	draw()
var category=0
const CATEGORIES=["Vše","Listiny","Dary","Výprava"]
func filter_by(n):
	category=n
	moving=-1
	reconcile()
	selected=""
	for key in r.data.slots:
		if key and accepts(key):
			selected=key
			break
	draw()

func accepts(id):
	if not category:return true
	if not id:return false
	return category==(1 if r.items[id].type=="listina" else 2 if r.items[id].type=="běžný" else 3)

func draw():
	reconcile()
	var ui=r.app.ui
	r.ch.say("Poutníkova brašna","","bag")
	var parent=r.ch.ui
	ui.body_text(parent,"PLAMENY    %d / 5      ·      PERA ÚSVITU    %d / 4      ·      %d PŘEDMĚTŮ"%[r.app.byti.s.count(),r.app.journey.feathers.size(),r.data.bag.size()],ui.gold,15)
	if not accepts(selected):selected=""
	var filters=HBoxContainer.new()
	parent.add_child(filters)
	for n in CATEGORIES.size():
		var b=ui.btn(filters,CATEGORIES[n],filter_by.bind(n))
		b.disabled=n==category
	var grid=GridContainer.new()
	parent.add_child(grid)
	grid.columns=5
	grid.add_theme_constant_override("h_separation",8)
	grid.add_theme_constant_override("v_separation",6)
	for i in r.data.slots.size():
		if moving<0 and not accepts(r.data.slots[i]):continue
		var slot=Slot.new()
		grid.add_child(slot)
		slot.setup(self,i,r.data.slots[i])
	ui.body_text(parent,"Vyber cílovou přihrádku. Obsazené pozice se prohodí." if moving>=0 else "Klikni na předmět nebo ho přetáhni do jiné přihrádky.",ui.silver,16)
	if grid.get_child_count()==0:ui.body_text(parent,"Zatím tu nic není.",ui.silver,16)
	if selected:
		var it=r.items[selected]
		preview(ui.bag_art,selected)
		r.ch.option("Zrušit přesun" if moving>=0 else "Přesunout    ·    "+it.name,toggle)
		var b=r.app.byti
		if not r.app.wild.riding() and not b.s.visiting:
			if selected in ["scope","sticks","letter","pip"] and not b.s.has("witness"):
				if relevant(selected,b.s.node) and b.near(b.target()):
					r.ch.option("Pokračovat u předmětu    ·    "+b.s.db.objects[b.target()].label,use_here.bind(selected,b.s.revision))
				else:r.ch.option("Sledovat další krok výpravy",r.app.tracker.track.bind("flames"))
			if selected=="fox_drop" and r.phase("spring")==2:r.ch.option("Najít žíznivou jabloň",r.focus.bind("spring",0))
			if selected=="whistle" and not r.inside() and (not r.app.in_village() or r.app.village.car==null):
				r.ch.option("Zapískat na lišky",whistle)
		if it.type=="běžný":r.ch.option("Zanechat jeden kus jako dar krajině",r.donate.bind(selected))
	if r.app.in_village():
		var sim=r.app.village.residents
		var stock=[]
		for key in sim.bag:
			if sim.bag[key]>0:stock.append(str(key)+" × "+str(int(sim.bag[key])))
		ui.body_text(parent,"U obyvatel    ·    %d Kč    "%int(sim.wallet)+"    ".join(stock))
	if r.app.byti.s.count():ui.body_text(parent,"Dary plamenů    ·    "+", ".join(r.app.byti.GIFTS.slice(0,r.app.byti.s.count())),ui.gold,17)
	r.ch.option("Zavřít brašnu    ·    "+r.app.keys.key("bag"),r.inventory)
func relevant(key,node):
	match key:
		"scope":return node.begins_with("voda.")
		"sticks":return node in ["coop.dvere","coop.hra","coop.stin"]
		"letter":return node.begins_with("sad.")
		"pip":return node.begins_with("byti.")
	return false
func use_here(id,rev):
	var b=r.app.byti
	if not r.inventory_open or not r.count_item(id) or rev!=b.s.revision or not relevant(id,b.s.node) or not b.near(b.target()):return
	r.inventory()
	b.use_target()
func whistle():
	if not r.inventory_open or not r.count_item("whistle") or r.inside():return
	r.inventory()
	r.app.wild.call_team()
func preview(parent,id):
	var it=r.items[id]
	var panel=ColorRect.new()
	parent.add_child(panel)
	panel.size=Vector2(400,630)
	panel.color=Color("09101ed4")
	var viewport=SubViewportContainer.new()
	panel.add_child(viewport)
	viewport.position=Vector2(12,4)
	viewport.size=Vector2(376,330)
	viewport.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var vp=SubViewport.new()
	vp.own_world_3d=true
	vp.transparent_bg=true
	vp.size=Vector2i(376,330)
	vp.render_target_update_mode=SubViewport.UPDATE_ONCE
	vp.msaa_3d=Viewport.MSAA_2X
	viewport.add_child(vp)
	var cam=Camera3D.new()
	vp.add_child(cam)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=2.58
	cam.position=Vector3(1.2,1.8,6.)
	cam.look_at(Vector3.ZERO)
	cam.current=true
	for row in [[Vector3(-3,4,4),"ffdb9c",1.14],[Vector3(3,2,-2),"96dcff",1.1],[Vector3(4,0,3),"dfafea",.64]]:
		var light=DirectionalLight3D.new()
		vp.add_child(light)
		light.light_energy=row[2]
		light.light_color=Color(row[1])
		light.position=row[0]
		light.look_at(Vector3.ZERO)
	var f=r.app.forge
	var pivot=f.group(vp)
	pivot.look_at(cam.position)
	for radius in [1.01,1.08]:f.ring(pivot,Vector3.FORWARD*.6,radius,.007,f.mat("997249",.58)).rotation.x=PI*.5
	Model.make(f,pivot,id,Vector3.ZERO,1.,mini(2,r.count_item(id)) if id=="sticks" else 1).rotate_y(-.65)
	var ui=r.app.ui
	var v=VBoxContainer.new()
	panel.add_child(v)
	v.position=Vector2(34,331)
	v.size=Vector2(332,267)
	v.add_theme_constant_override("separation",12)
	ui.body_text(v,it.type.to_upper()+"    /    %02d    ·    %d ks"%[r.data.slots.find(id)+1,r.count_item(id)],ui.gold,15)
	ui.body_text(v,it.name,ui.cream,23)
	ui.body_text(v,it.description,ui.silver,18)
	if id in ["sticks","scope","pip","letter"]:ui.body_text(v,"Chráněno    ·    použití v příběhu",Color("96e3d3"),15)
