extends Button
var source
var slot
var key
func setup(panel,n,id):
	source=panel
	slot=n
	key=id
	custom_minimum_size=Vector2(131,60)
	clip_text=true
	add_theme_font_size_override("font_size",14)
	var r=panel.r
	var active=key!="" and key==panel.selected
	var style=StyleBoxFlat.new()
	style.bg_color=Color("213d45" if active else "162136" if id else "101929")
	style.set_border_width_all(1)
	style.border_color=Color("efc47e" if active else "36515f")
	add_theme_stylebox_override("normal",style)
	add_theme_color_override("font_color",Color("f6ce8e" if active else "c3dddd" if id else "5c708e"))
	text="%02d"%(slot+1)
	if id!="":
		var it=r.items[id]
		text+="    "+it.symbol+"   × "+str(r.count_item(id))+"\n"+(it.name if it.name.length()<16 else it.name.left(14)+"…")
		tooltip_text=it.name+"\n"+it.description
	pressed.connect(panel.click.bind(slot))
func _get_drag_data(_pos):
	if not key:return null
	var l=Label.new()
	l.text=source.r.items[key].name
	l.add_theme_color_override("font_color",Color("fcd88d"))
	l.add_theme_constant_override("outline_size",6)
	set_drag_preview(l)
	return {"panel":source,"slot":slot,"id":key}
func _can_drop_data(_pos,data):
	return data is Dictionary and data.get("panel")==source and data.get("slot",-1)!=slot and source.r.data.slots.find(data.get("id",""))==data.get("slot",-1)
func _drop_data(pos,data):
	if _can_drop_data(pos,data):source.move_item(data.slot,slot)
