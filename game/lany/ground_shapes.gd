extends RefCounted
# Ground triangles use the same NW/NE/SW diagonal as GodotPhysics height fields.
# Divide Y by step before applying uniform scale. Keep the 50 cm carved stream
# and 2 m grid separate, otherwise interpolation would fill in the river.
const LIMIT=24
var recent:Dictionary={}

func attach(tile:MeshInstance3D,key:Vector2i,land)->StaticBody3D:
	var body:=StaticBody3D.new()
	var parts:Array
	if recent.has(key):
		parts=recent[key]
		recent.erase(key)
	else:
		parts=build(tile,key,land)
	recent[key]=parts
	if recent.size()>LIMIT:recent.erase(recent.keys()[0])
	for part in parts:
		var shape:=CollisionShape3D.new()
		shape.shape=part[0]
		shape.transform=part[1]
		body.add_child(shape)
	tile.add_child(body)
	return body

func build(tile,key,land)->Array:
	var cells:=int(land.meta.cells)
	var x0:int=key.x*cells
	var z0:int=key.y*cells
	var w:=mini(cells,land.columns-1-x0)
	var h:=mini(cells,land.rows_total-1-z0)
	var banks:bool=tile.mesh.surface_get_array_len(0)>(w+1)*(h+1)
	# Fallback for other physics backends, which may tessellate in reverse.
	if ProjectSettings.get_setting("physics/3d/physics_engine") not in ["DEFAULT","GodotPhysics3D"]:
		return [[tile.mesh.create_trimesh_shape(),Transform3D.IDENTITY]]
	if not banks:return [field(land,x0,z0,w,h,false)]
	# Merge equal runs vertically, keeping all rectangles strictly disjoint.
	var parts:=[]
	var active:={}
	var quads:Dictionary=land.channel.quads
	for z in range(z0,z0+h+1):
		var next:={}
		if z<z0+h:
			var row:int=z*(land.columns-1)
			var x:=x0
			while x<x0+w:
				var fine:=quads.has(row+x)
				var start:=x
				x+=1
				while x<x0+w and quads.has(row+x)==fine:x+=1
				var run:=Vector3i(start,x-start,int(fine))
				next[run]=active.get(run,z)
		for run in active:
			if not next.has(run):
				var top:int=active[run]
				parts.append(field(land,run.x,top,run.y,z-top,run.z==1))
		active=next
	return parts

func field(land,x:int,z:int,w:int,h:int,fine:bool)->Array:
	var stride:=4 if fine else 1
	var step:float=land.spacing/stride
	var width:=w*stride+1
	var depth:=h*stride+1
	var heights:=PackedFloat32Array()
	heights.resize(width*depth)
	if fine:
		var values:PackedFloat32Array=land.channel.values
		var quads:Dictionary=land.channel.quads
		for j in h:
			for i in w:
				var start:int=quads[(z+j)*(land.columns-1)+x+i]
				for v in 5:
					var offset:=(j*4+v)*width+i*4
					for u in 5:heights[offset+u]=values[start+2*(v*5+u)]/step
	else:
		var grid:PackedFloat32Array=land.heights
		for j in depth:
			var start:int=(z+j)*land.columns+x
			for i in width:heights[j*width+i]=grid[start+i]/step
	var map:=HeightMapShape3D.new()
	map.map_width=width
	map.map_depth=depth
	map.map_data=heights
	var center:Vector2=(Vector2(x+w*.5,z+h*.5)-land.grid_center)*land.spacing
	return [map,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*step),Vector3(center.x,0,center.y))]
