extends RefCounted
# XZ positions in village metres. The same strip is used for rendering and movement.
const CORE=8.
const STRIDE=51
var data={}
var table={}
var quads={}
var values=PackedFloat32Array()
var flights=[]
var decks=[]
var fall=Vector2.ZERO

func setup(cfg,directory):
	var path="res://lany/map.json"
	if not FileAccess.file_exists(path):return
	data=JSON.parse_string(FileAccess.get_file_as_string(path))
	if data.grid!=cfg.grid_id:
		data={}
		return
	values=FileAccess.get_file_as_bytes("res://lany/banks.bin").decompress_dynamic(12000000,FileAccess.COMPRESSION_DEFLATE).to_float32_array()
	for i in range(0,values.size(),STRIDE):quads[int(values[i])]=i+1
	for stream in data.streams:
		var rows=stream.rows
		if stream.flight>=0:
			var r=rows[int(stream.flight)]
			flights.append([Vector2(r[0],r[1]),Vector2(r[4],r[5])])
		if stream.id=="w195420739":
			fall=Vector2(rows[8][0],rows[8][1])
		for i in range(1,rows.size()):
			var r=rows[i-1]
			var s=rows[i]
			var a=Vector2(r[0],r[1])
			var b=Vector2(s[0],s[1])
			var key=Vector2i((a/CORE).floor())
			if not table.has(key):table[key]=[]
			table[key].append([a,b,r,s])
	var roads=JSON.parse_string(FileAccess.get_file_as_string(directory+"bridges.json"))
	for i in roads.size():
		var road=roads[i]
		var line=road[1]
		for j in range(1,line.size()):
			var a=line[j-1]
			var b=line[j]
			decks.append([Vector2(a[0],a[2]),Vector2(b[0],b[2]),road[0]*.5,i,a[1]+.10,b[1]+.10])

func in_bridge_area(x:float,z:float)->bool:
	return z>=950. and x<= -500.

func deck(p):
	if not in_bridge_area(p.x,p.y):return []
	var best=INF
	var found=[]
	for d in decks:
		var foot=Geometry2D.get_closest_point_to_segment(p,d[0],d[1])
		var dist=p.distance_to(foot)
		if dist<d[2] and dist<best:
			best=dist
			found=[d[3],lerpf(d[4],d[5],d[0].distance_to(foot)/d[0].distance_to(d[1])),d[2]-dist]
	return found

func near(p,limit=5.0):
	var origin=Vector2i((p/CORE).floor())
	var best=limit*limit
	var found=[]
	var count=ceili((limit+1.)/CORE)
	for i in range(-count,count+1):
		for j in range(-count,count+1):
			for seg in table.get(origin+Vector2i(i,j),[]):
				var q=Geometry2D.get_closest_point_to_segment(p,seg[0],seg[1])
				var d=q.distance_squared_to(p)
				if d>=best:continue
				var n=Vector2(seg[2][4],seg[2][5])
				var t=seg[0].distance_to(q)/maxf(.001,seg[0].distance_to(seg[1]))
				best=d
				found=[q,n,lerpf(seg[2][3],seg[3][3],t),lerpf(seg[2][2],seg[3][2],t),sqrt(d)]
	return found

func wet(p,margin=0.):
	if not deck(p).is_empty():return false
	var row=near(p,2.4+margin)
	return not row.is_empty() and row[4]<=row[2]+margin

func covered(a,b):
	var count=maxi(1,ceili(a.distance_to(b)/.52))
	for i in range(count+1):
		if wet(a.lerp(b,float(i)/count)):return true
	return false

func restore(p):
	var bridge=deck(p)
	if bridge:
		if bridge[2]>.53:return p
		for d in decks:
			var q=Geometry2D.get_closest_point_to_segment(p,d[0],d[1])
			if q.distance_to(p)<d[2]:return q
	var row=near(p,2.6)
	if not row or row[4]>row[2]+.32:return p
	var dir=row[1]*(-1 if (p-row[0]).dot(row[1])<0. else 1)
	return row[0]+dir*(row[2]+.68)

func patch_y(at,x,z):
	var i=mini(floori(4*x),3)
	var j=mini(floori(4*z),3)
	var k=at+(i+5*j)*2
	var u=4.*x-i
	var v=4.*z-j
	if u+v<=1.:return values[k]*(1.-u-v)+values[k+2]*u+values[k+10]*v
	return values[k+12]*(u+v-1.)+values[k+2]*(1.-v)+values[k+10]*(1.-u)

func append_patch(at,x,z,vertices,normals,uv,detail,indices):
	var start=vertices.size()
	for j in 5:
		for i in 5:
			var k=at+2*(j*5+i)
			var dx=(values[k+2 if i<4 else k]-values[k-2 if i>0 else k])*(2. if i==0 or i==4 else 1.)
			var dz=(values[k+10 if j<4 else k]-values[k-10 if j>0 else k])*(2. if j==0 or j==4 else 1.)
			var px=x*2.+i*.5
			var pz=z*2.+j*.5
			vertices.append(Vector3(px-900.,values[k],pz-1350.))
			normals.append(Vector3(-dx,1.,-dz).normalized())
			uv.append(Vector2(px/1800.,pz/2700.))
			detail.append(Vector2(1.,values[k+1]))
			if i==4 or j==4:continue
			var a=start+j*5+i
			indices.append_array(PackedInt32Array([a,a+1,a+5,a+1,a+6,a+5]))
