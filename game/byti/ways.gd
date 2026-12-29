extends RefCounted
# Chainage measured along the actual projected polyline, starting at Trosky.
const STEP=500.
const REACH=4.5
const NAMES=["Nádvoří","Pod věžemi","Mezi borovicemi","Na rozcestí","Úvoz","Pod jeskyní","U kamene","Nad údolím","Jižní mez","Za humny","U lesa","Sýkořická cesta","U zahrad","Žernov"]
var a
var b
var line=PackedVector2Array()
var lengths=PackedFloat64Array()
var stones=[]
var crossing=0.
func setup(controller):
	b=controller
	a=b.a
	line=a.geo.route.duplicate()
	line.reverse()
	lengths.append(0.)
	for i in range(1,line.size()):
		var end=lengths[-1]+line[i-1].distance_to(line[i])
		lengths.append(end)
		if line[i-1].y> -2585 and line[i].y<= -2585:
			crossing=lerp(lengths[i-1],end,inverse_lerp(line[i-1].y,line[i].y,-2585.))
	for k in range(1+floori(lengths[-1]/STEP)):
		var p=along(k*STEP)
		var normal=(along(k*STEP+2.)-along(k*STEP-2.)).normalized().orthogonal()
		stones.append({"p":p,"village":k*STEP>crossing,"offset":normal*1.52 if k else Vector2(-1.6,-.64),"name":NAMES[k] if k<NAMES.size() else str(k)})
func along(m):
	if m<=0.:return line[0]
	if m>=lengths[-1]:return line[-1]
	var i=lengths.bsearch(m)
	return line[i-1].lerp(line[i],inverse_lerp(lengths[i-1],lengths[i],m))
func chain(p):
	var best=INF
	var m=0.
	for i in range(1,line.size()):
		var x=Geometry2D.get_closest_point_to_segment(p,line[i-1],line[i])
		if p.distance_squared_to(x)<best:
			best=p.distance_squared_to(x)
			m=lengths[i-1]+line[i-1].distance_to(x)
	return m
func heading(p,goal,village):
	var cross_map=a.in_village()!=village
	if not cross_map and p.distance_to(goal)<135.:return [goal,""]
	var start=chain(p)
	var end=chain(goal)
	# The detailed village only connects at this road. Aim beyond the seam.
	if cross_map:
		if absf(start-crossing)<62. or p.distance_to(along(crossing))<87.:
			return [along(crossing+(45. if village else -45.)),"průchod"]
		end=crossing
	if absf(end-start)>60. and (cross_map or p.distance_to(along(start))<85. and goal.distance_to(along(end))<165.):
		return [along(start+signf(end-start)*minf(32.,absf(end-start))),"po stezce"]
	return [along(crossing+(45. if village else -45.)),"průchod"] if cross_map else [goal,""]
func current():
	if a.rpg.inside() or a.title or a.editing or a.wild.riding():return -1
	if a.in_village() and (a.village.car!=null or a.village.free or a.village.residents.following!=""):return -1
	for i in stones.size():
		var s=stones[i]
		if s.village==a.in_village() and a.point().distance_to(s.p)<=REACH:return i
	return -1
func describe(i):
	return "%02d    ·    %s    /    %d m"%[i+1,stones[i].name,i*500]
func menu():
	var origin=current()
	if origin<0:return
	b.c.say("Cestovní kameny","Stojíš u kamene "+describe(origin)+". Vzdálenost se počítá od ohně po stezce.","book")
	for i in stones.size():
		if origin!=i:b.c.option(describe(i),select.bind(i))
	b.c.option("Zpět na cestu",b.c.close)
func select(i):
	if i<0 or i>=stones.size():return
	var origin=current()
	b.c.say(stones[i].name,describe(i),"book")
	if origin>=0 and origin!=i:
		b.c.option("Cestovat od kamene "+stones[origin].name,depart.bind(origin,i))
	elif origin==i:
		b.c.option("Vybrat jiný kámen",menu)
	else:
		a.ui.body_text(b.c.ui,"Dojdi pěšky do 4,5 m od kteréhokoliv kamene. Na spřežení nejprve zastav a sesedni.")
	if origin!=i:b.c.option("Ukázat směr na kompasu",track.bind(i))
	b.c.option("Zpět do atlasu",a.ui.atlas)
	b.c.option("Zavřít",b.c.close)
func track(i):
	b.record.stone=i
	a.tracker.track("stone")
func depart(origin,i):
	if origin<0 or origin!=current() or i<0 or i>=stones.size() or origin==i or a.loading or b.blocked():return false
	var s=stones[i]
	a.loading=true
	a.ui.panel("loading","Cestovní kameny",660,150)
	a.ui.label(a.ui.card,"Po stezce k místu "+s.name+"…",18,a.ui.gold)
	if DisplayServer.get_name()!="headless":await RenderingServer.frame_post_draw
	a.loading=false
	if origin!=current():a.play();return false
	if s.village:
		if not a.in_village():a.old_world(s.p)
		else:
			a.village.teleport_local(s.p-a.ORIGIN)
			a.play()
		var v=a.village
		v.move_camera(1.)
	else:
		a.arrive(s.p if i!=0 else a.START)
	if b.c.last_scene!=int(a.in_village()):b.c.build()
	b.sites.refresh()
	if a.tracker.focus=="stone" and int(b.record.get("stone",-1))==i:a.tracker.select_goal("")
	a.tracker.clock=0.
	if current()!=i:
		a.ui.note("Ke kameni se nepodařilo dojít.")
		return false
	a.ui.note(describe(i))
	a.save_path("pout")
	return true
func build(parent):
	var f=a.forge
	var jade=f.mat("80f4da",1.3)
	var bronze=f.mat("d2a570",.58)
	for i in stones.size():
		var s=stones[i]
		if a.in_village()!=s.village:continue
		var p=s.p-(a.ORIGIN if s.village else Vector2.ZERO)
		var node=f.group(parent,b.c.ground(p+s.offset))
		node.rotation.y=atan2(-s.offset.x,-s.offset.y)
		f.cyl(node,Vector3.UP*.13,.47,.3,f.pbr("stone"))
		f.box(node,Vector3.UP*.76,Vector3(.52,1.28,.34),f.pbr("stone"))
		for y in [.34,1.32]:f.box(node,Vector3.UP*y,Vector3(.56,.055,.38),bronze)
		f.ring(node,Vector3.UP*1.75,.315,.044,bronze).rotation.x=PI*.5
		f.box(node,Vector3.UP*1.75,Vector3.ONE*.225,jade).rotation=Vector3(.5,.2,.79)
		var tag=a.rpg.tag(node,"%02d"%(i+1))
		tag.position.y=2.41
		tag.visibility_range_end=30.
		tag.modulate=Color("f7df9d")
