extends RefCounted
# Disk work only on the reader. Scene nodes and rendering stay on the main
# thread, detached until handed to world.gd. Each group is consumed once.
const Objects=preload("res://objects.gd")
var reader:=Thread.new()
var holder:=Node3D.new()
var objects=Objects.new()
var layers:={}
var rows:Dictionary={}
var phase:=0
var cursor:=0
var cells:Array=[]
var grid:String
var skip:Dictionary={}
var fallback:Dictionary={}

func begin(cfg,channel,background:=true):
	grid=cfg.grid_id
	for n in channel.get("skip",[]):skip[int(n)]=true
	for n in channel.get("fallback",[]):fallback[int(n)]=true
	holder.add_child(objects)
	for key in ["Budovy","Vegetace","Silnice","Voda","Ploty"]:
		var layer:=Node3D.new()
		layer.name=key
		layers[key]=layer
		holder.add_child(layer)
	if not background or reader.start(read,Thread.PRIORITY_LOW)!=OK:rows=read()

func read():
	var doors=JSON.parse_string(FileAccess.get_file_as_string("res://custom/residents.json")).get("doors",{})
	var houses=JSON.parse_string(FileAccess.get_file_as_string("res://generated/buildings.json"))
	for row in houses:
		if doors.has(row.id):
			for detail in row.details:
				if detail[0]=="door":
					detail[1]=doors[row.id].get("position",detail[1])
					detail[2]=doors[row.id].get("angle",detail[2])
	var v6=JSON.parse_string(FileAccess.get_file_as_string("res://assets/v6/world.json"))
	if not v6 is Dictionary or v6.get("source_grid_id","")!=grid:v6={}
	var v7=JSON.parse_string(FileAccess.get_file_as_string("res://assets/v7/world.json"))
	if not v7 is Dictionary or v7.get("source_grid_id","")!=grid:v7={}
	var decor=JSON.parse_string(FileAccess.get_file_as_string("res://assets/v5/decor.json"))
	var plants:Array=[]
	if decor is Dictionary and decor.get("source_grid_id","")==grid:
		var original:Array=decor.vegetation
		original.append_array(decor.extra)
		var suppress:Dictionary={}
		for i in v6.get("suppress_v5",[]):suppress[int(i)]=true
		for i in original.size():
			if not suppress.has(i):plants.append(original[i])
		plants.append_array(v6.get("extra",[]))
		plants.append_array(v7.get("extra",[]))
	else:
		plants=JSON.parse_string(FileAccess.get_file_as_string("res://generated/vegetation.json"))
		skip=fallback
	v6.erase("extra")
	v7.erase("extra")
	return {"houses":houses,"plants":plants,"v6":v6,"v7":v7}

func advance(budget_us:int):
	if phase==4:return
	if reader.is_started():
		if budget_us>0 and reader.is_alive():return
		rows=reader.wait_to_finish()
	var end:=Time.get_ticks_usec()+budget_us
	while phase<4:
		if phase==0 or phase==2:
			var source:Array=rows.houses if phase==0 else rows.plants
			var limit:=mini(cursor+(1 if phase==0 else 128),source.size())
			while cursor<limit:
				if phase==0:objects.building(source[cursor],layers.Budovy)
				elif not skip.has(cursor):objects.plant(source[cursor])
				source[cursor]=null
				cursor+=1
			if cursor==source.size():
				source.clear()
				cells=objects.groups.keys()
				phase+=1
				cursor=0
		else:
			if cursor<cells.size():
				objects.flush_cell(layers.Budovy if phase==1 else layers.Vegetace,cells[cursor])
				cursor+=1
			if cursor==cells.size():
				objects.groups.clear()
				cells.clear()
				phase+=1
				cursor=0
		if budget_us>0 and Time.get_ticks_usec()>=end:return

func install(host):
	advance(0)
	for node in holder.get_children():
		holder.remove_child(node)
		host.add_child(node)
	host.objects=objects
	host.layers=layers
	discard()

func discard():
	if reader.is_started():reader.wait_to_finish()
	holder.free()
