extends MeshInstance3D
# A coarser copy of the same heightfield behind the streaming ring in panoramic views.
func setup(land):
	var verts=PackedVector3Array()
	var colors=PackedColorArray()
	var normal=PackedVector3Array()
	var idx=PackedInt32Array()
	var rng=RandomNumberGenerator.new()
	rng.seed=86427
	var ridges=[]
	# Match the 3 m DMR under the towers. Share the outermost vertex of each strip.
	var axis=range(-720,-144,12)+range(-144,144,3)+range(144,721,12)
	var stride=axis.size()
	for j in stride:
		for i in stride:
			var x=axis[i]
			var z=axis[j]
			var p=land.ground(x,z)
			verts.append(p-Vector3.UP*lerpf(.24,4.,smoothstep(144.,252.,maxi(absi(x),absi(z)))))
			var soil=land.soil.get_pixelv(land.pixel(x,z))
			var light=clampf(.62+(land.altitude(x,z-12)-p.y)/16.,.3,1.)
			colors.append(Color("607658").lerp(Color("214139"),soil.g)*light)
			normal.append(Vector3.UP)
			# Only render the distant canopy in the three perspective views.
			if x%12==0 and z%12==0 and (soil.g>.36 or (p.y< -26. and rng.randf()<.19)) and x*x+z*z>124*124 and x*x+z*z<541*541:
				for k in 3:
					var height=rng.randf_range(10.,23.)
					var crown=p+Vector3(rng.randf_range(-6.,6.),height*.5-6.,rng.randf_range(-6.,6.))
					ridges.append(Transform3D(Basis.from_scale(Vector3(8.,height,8.)),crown))
			if i<stride-1 and j<stride-1:
				var k=i+stride*j
				idx.append_array(PackedInt32Array([k,k+1,k+stride,k+1,k+stride+1,k+stride]))
	var arrays=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=verts
	arrays[Mesh.ARRAY_COLOR]=colors
	arrays[Mesh.ARRAY_NORMAL]=normal
	arrays[Mesh.ARRAY_INDEX]=idx
	mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://labyrinth/panorama.gdshader")
	material_override=mat
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if not ridges.is_empty():
		var cones=CylinderMesh.new()
		cones.radial_segments=5
		cones.height=1.
		cones.top_radius=0.
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=cones
		mm.instance_count=ridges.size()
		for i in ridges.size():mm.set_instance_transform(i,ridges[i])
		var fringe=MultiMeshInstance3D.new()
		fringe.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		fringe.multimesh=mm
		var leaf=ShaderMaterial.new()
		leaf.shader=preload("res://labyrinth/panorama.gdshader")
		leaf.set_shader_parameter("crown",true)
		fringe.material_override=leaf
		add_child(fringe)
	hide()
