extends RefCounted
## Closed roof shell from the original cadastral roof facets. No decorative beams
## on triangle seams. The visible cap, underside and fascia share exact vertices.
const TOP:=.065
const BOTTOM:=-.15

static func point(p:Array)->Vector3:
	return Vector3(p[0],p[1],p[2])

static func edge_key(a:Vector3,b:Vector3)->String:
	var sa:=str(Vector3i(roundi(a.x*1000),roundi(a.y*1000),roundi(a.z*1000)))
	var sb:=str(Vector3i(roundi(b.x*1000),roundi(b.y*1000),roundi(b.z*1000)))
	return sa+"/"+sb if sa<sb else sb+"/"+sa

static func facet(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,origin:Vector3,horizontal:Vector3,up:Vector3,scale_m:float):
	for v in [a,b,c]:
		var p:Vector3=v-origin
		st.set_uv(Vector2(horizontal.dot(p),-up.dot(p))/scale_m)
		st.add_vertex(p)

static func build(points:Array,origin:Vector3,cover:Material,fascia:Material)->ArrayMesh:
	var top:=SurfaceTool.new()
	var rim:=SurfaceTool.new()
	for st in [top,rim]:
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.set_smooth_group(-1)
	var edges:Dictionary={}
	for i in range(0,points.size(),3):
		var a:=point(points[i]);var b:=point(points[i+1]);var c:=point(points[i+2])
		var n:Vector3=(b-a).cross(c-a)
		if n.length_squared()<.00000001:continue
		# Godot uses clockwise front faces; top faces must face the sky.
		if n.y>0.0:
			var tmp:=b;b=c;c=tmp;n=-n
		n=n.normalized()
		var horizontal:=Vector3(-n.z,0,n.x).normalized()
		if horizontal.length_squared()<.1:horizontal=Vector3.RIGHT
		if horizontal.x<0 or (absf(horizontal.x)<.001 and horizontal.z<0):horizontal=-horizontal
		var up:=n.cross(horizontal).normalized()
		if up.y<0:up=-up
		var t:=Vector3.UP*TOP;var d:=Vector3.UP*BOTTOM
		facet(top,a+t,b+t,c+t,origin,horizontal,up,1.85)
		facet(rim,a+d,c+d,b+d,origin,horizontal,up,2.0)
		var corners:=[a,b,c]
		for j in 3:
			var p:Vector3=corners[j];var q:Vector3=corners[(j+1)%3]
			var key:=edge_key(p,q)
			if edges.has(key):edges[key][0]+=1
			else:edges[key]=[1,p,q]
	for edge in edges.values():
		if edge[0]!=1:continue
		var a:Vector3=edge[1];var b:Vector3=edge[2]
		var h:=Vector3(b.x-a.x,0,b.z-a.z).normalized()
		if h.length_squared()<.01:h=Vector3.RIGHT
		var t:=Vector3.UP*TOP;var d:=Vector3.UP*BOTTOM
		facet(rim,b+t,a+t,a+d,origin,h,Vector3.UP,1.0)
		facet(rim,b+t,a+d,b+d,origin,h,Vector3.UP,1.0)
	top.generate_normals();top.generate_tangents()
	top.set_material(cover)
	var mesh:=top.commit()
	rim.generate_normals();rim.generate_tangents()
	rim.set_material(fascia)
	return rim.commit(mesh)

# Only horizontal edges shared by two descending roof planes receive a ridge cap.
static func ridge(points:Array,origin:Vector3,material:Material)->ArrayMesh:
	var edges:={}
	for i in range(0,points.size(),3):
		var face:=[point(points[i]),point(points[i+1]),point(points[i+2])]
		for j in 3:
			var a:Vector3=face[j];var b:Vector3=face[(j+1)%3];var c:Vector3=face[(j+2)%3]
			if absf(a.y-b.y)>.012 or minf(a.y,b.y)-c.y<.03:continue
			var k:=edge_key(a,b)
			if not edges.has(k):edges[k]=[a,b,0]
			edges[k][2]+=1
	var tool:=SurfaceTool.new();tool.begin(Mesh.PRIMITIVE_TRIANGLES);tool.set_smooth_group(-1)
	var used:=false
	for edge in edges.values():
		if edge[2]!=2:continue
		var a:Vector3=edge[0];var b:Vector3=edge[1]
		var along:=a.direction_to(b);var side:=along.cross(Vector3.UP).normalized()
		for sign_value:float in [-1,1]:
			var crest:=Vector3.UP*(TOP+.115)
			var lip:=side*.15*sign_value+Vector3.UP*(TOP-.018)
			var x:=a+crest;var y:=b+crest;var z:=b+lip;var w:=a+lip
			if (y-x).cross(z-x).y>0:
				facet(tool,x,z,y,origin,along,side,.9);facet(tool,x,w,z,origin,along,side,.9)
			else:
				facet(tool,x,y,z,origin,along,side,.9);facet(tool,x,z,w,origin,along,side,.9)
		used=true
	if not used:return null
	tool.generate_normals();tool.generate_tangents();tool.set_material(material)
	return tool.commit()
