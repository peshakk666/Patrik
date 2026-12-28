extends GraphEdit
# The graph and the inspector edit the same draft records.
signal selected_topic(index:int)
signal links_changed
var records:Array
func setup(data:Array,selection:int):
	records=data;custom_minimum_size=Vector2(360,248);right_disconnects=true
	show_grid=false;minimap_enabled=false;show_menu=false
	for i in records.size():
		var topic:Dictionary=records[i]
		var view:=GraphNode.new();view.name=topic.key;view.title=topic.title;view.resizable=false
		view.custom_minimum_size.x=145;view.selected=i==selection
		var point:Array=topic.get("graph_xy",[20+(i%3)*214,25+(i/3)*154]);view.position_offset=Vector2(point[0],point[1]);add_child(view)
		var entry:=Label.new();entry.text="Replika";view.add_child(entry)
		view.set_slot(0,true,0,Color("#91cdb0"),false,0,Color.WHITE)
		for j in topic.answers.size():
			var answer:Dictionary=topic.answers[j];var text:=Label.new();text.text=answer.label;text.clip_text=true;view.add_child(text)
			view.set_slot(j+1,false,0,Color.WHITE,true,0,Color("#d9b677"))
		view.dragged.connect(func(_from,to):topic.graph_xy=[to.x,to.y])
		view.gui_input.connect(func(event):
			if event is InputEventMouseButton and event.double_click and event.pressed:selected_topic.emit(i))
	for topic in records:
		for j in topic.answers.size():
			var target:String=topic.answers[j].next
			if target!="":connect_node(topic.key,j,target,0)
	connection_request.connect(func(from,port,to,_in_port):link(from,port,to))
	disconnection_request.connect(func(from,port,to,_in_port):
		disconnect_node(from,port,to,0);link(from,port,""))
func link(from:StringName,port:int,to:StringName):
	for topic in records:
		if topic.key!=String(from) or port<0 or port>=topic.answers.size():continue
		var answer:Dictionary=topic.answers[port]
		if answer.next!="" and is_node_connected(from,port,answer.next,0):disconnect_node(from,port,answer.next,0)
		answer.next=String(to)
		if to!=&"":connect_node(from,port,to,0)
		links_changed.emit();return
