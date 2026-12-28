extends RefCounted
const A=preload("res://assets/art.gd")
const B=preload("res://assets/v5_art.gd")
# Lightweight distant silhouettes with wind, consistent row placement and seasonal colour.
static func grass()->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for i in 5:
		var a:=i*2.39996
		var d:=Vector3(cos(a),0,sin(a))
		var side:=Vector3(-d.z,0,d.x)
		var p:=d*.12
		var c:=Color(["719447","8daf50","64863e"][i%3])
		A.triangle(st,p-side*.055,p+side*.055,p+d*.18+Vector3.UP*(.33+.055*i),c)
	return A.foliage(st)
static func crop(k:String)->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var corn:=k=="corn"
	for i in (6 if corn else 10):
		var p:=Vector3((i%3-1)*.32,0,(i/3.0-1.)*.32)
		var h:=(1.68 if corn else .77)+.12*sin(i*2.4)
		var c:=Color("789c49" if corn else "c4a34e")
		var tip:=p+Vector3.UP*h
		for j in 2:
			var angle:=i*2.4+j*PI/2
			var side:=Vector3(cos(angle),0,sin(angle))
			A.triangle(st,p-side*.04,p+side*.04,tip,c)
			var root:=p+Vector3.UP*h*.48
			A.triangle(st,root-side*.035,root+side*.04,root+side*(.43 if corn else .18)+Vector3.UP*.27,c.lightened(.12))
			A.triangle(st,tip-Vector3.UP*.16-side*.075,tip-Vector3.UP*.16+side*.075,tip+Vector3.UP*.10,Color("d8b843" if corn else "e1c477"))
	var mesh:=A.foliage(st,false,true)
	var mat:ShaderMaterial=mesh.surface_get_material(0)
	mat.set_shader_parameter("crop_kind",2 if corn else 1)
	return mesh

# Three-layer conifers and faceted broadleaf crowns, used beyond close inspection.
static func tree_proxy(kind:String,bounds:AABB)->ArrayMesh:
	var st:=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES);st.set_smooth_group(-1)
	var c:=Color(B.TREE_COLORS[kind])
	var center:=bounds.get_center()
	var size:=bounds.size
	if kind in ["spruce","fir"]:
		for j in 3:
			var r:=1.-float(j)*.25
			var y:=bounds.position.y+size.y*(.03+j*.23)
			var top:=Vector3(center.x,y+size.y*.48,center.z)
			for i in 7:
				var a:=i*TAU/7.;var b:=a+TAU/7.
				var p:=Vector3(center.x+cos(a)*size.x*.5*r,y,center.z+sin(a)*size.z*.5*r)
				var q:=Vector3(center.x+cos(b)*size.x*.5*r,y,center.z+sin(b)*size.z*.5*r)
				A.triangle(st,p,q,top,c.lightened(.05*j))
				A.triangle(st,p,Vector3(center.x,y,center.z),q,c.darkened(.25))
	else:
		for i in 3:
			var a:=i*TAU/3.
			var p:=center+Vector3(cos(a)*size.x*.14,0,sin(a)*size.z*.14)
			B.blob(st,p,size*Vector3(.34,.44,.34),c.lightened(.045*i),i+73,3,6)
	var result:=A.foliage(st,kind in B.EVERGREEN)
	var material:ShaderMaterial=result.surface_get_material(0)
	material.set_shader_parameter("tree_crown",true)
	return result
