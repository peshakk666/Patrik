extends RefCounted

static func pick(pool:Array,rng:RandomNumberGenerator):
	return pool[rng.randi_range(0,pool.size()-1)]

static func generate(settings:Dictionary,doors:Dictionary,custom:Dictionary,count:int,spawn:Vector2,points:Array)->Dictionary:
	var homes:Array=[]
	var jobs:Array=[]
	for id in doors:
		match doors[id].kind:
			"individualresidence","residential","house","collectiveresidence": homes.append(id)
			"publicservices","agriculture","industrial","office","commerceandservices": jobs.append(id)
	homes.sort_custom(func(a,b):return spawn.distance_squared_to(points[doors[a].node])<spawn.distance_squared_to(points[doors[b].node]))
	# Alternate both settlement centres; each household shares one entrance.
	var south:Array=homes.duplicate()
	south.sort_custom(func(a,b):return Vector2(-165,564).distance_squared_to(points[doors[a].node])<Vector2(-165,564).distance_squared_to(points[doors[b].node]))
	var ordered:Array=[]
	for i in homes.size():
		for candidate in [homes[i],south[i]]:
			if candidate not in ordered:ordered.append(candidate)
	homes=ordered
	var result:={}
	if homes.is_empty():return result
	var ids:Array=[]
	for i in count: ids.append("obyv-%04d"%(i+1))
	for id in custom:
		if id not in ids: ids.append(id)
	var household_index:=0
	var left:=0
	var family:=""
	var slot:=0
	var household_size:=0
	for i in ids.size():
		var id:String=ids[i]
		var rng:=RandomNumberGenerator.new()
		rng.seed=hash("%s/%s"%[settings.seed,id])
		if left==0:
			household_index+=1
			left=rng.randi_range(1,4)
			family=pick(settings.surnames,rng)
			household_size=left;slot=0
		left-=1;slot+=1
		var home:String=homes[(household_index-1)%homes.size()]
		var female:=rng.randf()<.5
		var traits:={}
		for key in ["přátelskost","společenskost","ochota","trpělivost","agresivita","důvěra","pracovitost","humor","zvědavost"]: traits[key]=rng.randf()
		var age:=rng.randi_range(18,84)
		var work:String="exit" if jobs.is_empty() or i%4==0 else pick(jobs,rng)
		var p:Dictionary={"id":id,"first":pick(settings.first_f if female else settings.first_m,rng),"last":((family.trim_suffix("ý")+"á") if family.ends_with("ý") else family.trim_suffix("a")+"ová") if female else family,"nick":pick(settings.nicknames,rng),"age":age,"sex":"žena" if female else "muž","height":rng.randf_range(1.54,1.94),"width":rng.randf_range(.86,1.17),"hair":pick(["523d32","c2a277","6b4c37","aaa49a"],rng),"outfit":pick(settings.coats,rng),"style":rng.randi_range(0,7),"home":home,"work":work,"job":"v penzi" if age>=67 else ("dojíždí" if work=="exit" else str({"agriculture":"zemědělec","publicservices":"správce","industrial":"technik","office":"úředník"}.get(doors[work].kind,"prodavač"))),"traits":traits,"offset":rng.randi_range(-24,24),"inventory":{"pohlednice":2},"money":rng.randi_range(100,980),"relations":{},"affinity":0,"reputation":0,"memory":[],"schedule_week":settings.weekday.duplicate(true),"schedule_rest":settings.weekend.duplicate(true)}
		p.household_type=["","jednotlivec","pár","rodina","spolubydlící"][household_size]
		if household_size==3 and slot==3:
			p.age=rng.randi_range(10,17);p.height=rng.randf_range(1.38,1.67);p.job="student";p.work="exit"
		p.clothing=["tričko","mikina","bunda","pracovní oděv"][p.style%4]
		p.footwear="pracovní boty" if p.style%4==3 else "tenisky"
		p.merge(custom.get(id,{}),true)
		if p.home not in homes:p.home=home
		if p.work!="exit" and not doors.has(p.work):p.work=work
		p.household="dom-"+str(p.home)
		p.state="AT_HOME";p.place=p.home;p.dest=p.home;p.goal="AT_HOME";p.route=[];p.node=int(doors[p.home].node);p.xy=points[p.node];p.hold=0.;p.paid_day=-1;p.stuck=0.
		result[id]=p
	var families:={}
	for p in result.values():
		if not families.has(p.home):families[p.home]=[]
		families[p.home].append(p.id)
	for i in ids.size():
		var p:Dictionary=result[ids[i]]
		p.members=families[p.home].duplicate()
		p.friend=ids[(i+1)%ids.size()]
		p.relations[p.friend]="přátelství" if p.traits["společenskost"]>.6 else "známost"
		if ids.size()>3:
			var neighbor=ids[(i+2)%ids.size()]
			p.relations[neighbor]="rivalita" if p.traits["agresivita"]>.76 else "sousedství"
		for member in p.members:
			if member!=p.id:p.relations[member]={"pár":"partnerství","rodina":"rodina","spolubydlící":"spolubydlící"}.get(p.household_type,"soused")
	return result
