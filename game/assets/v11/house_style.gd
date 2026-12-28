extends RefCounted
const Art = preload("res://assets/art.gd")
const SURFACES = {
	"lime_ivory":["lime","fffaf0"],"lime_sand":["lime","f3dfa9"],
	"lime_sage":["lime","ccdac5"],"lime_rose":["lime","efc9ae"],
	"wood_pine":["boarding","fff0db"],"wood_smoke":["boarding","d2c8b7"],
	"wood_logs":["logs","ffebd4"],"fieldstone":["fieldstone","ffffff"],
	"clay":["clay","fff2dd"],"clay_umber":["clay","d4c0ac"],
	"shakes":["shakes","fff8ea"],"slate":["slate","edf2ff"],"zinc":["zinc","edf4f2"]
}

static func material(key:String)->ShaderMaterial:
	var source:Array=SURFACES[key]
	var result:=ShaderMaterial.new()
	result.shader=preload("res://assets/v11/surface.gdshader")
	var path:="res://assets/v11/"+str(source[0])
	result.set_shader_parameter("skin",Art.load_texture(path+".png"))
	result.set_shader_parameter("relief",Art.load_texture(path+"_n.png"))
	result.set_shader_parameter("tint",Color(source[1]))
	result.set_shader_parameter("roof",key in ["clay","clay_umber","slate","shakes","zinc"])
	result.set_shader_parameter("sheet_metal",key=="zinc")
	return result

static func profile(row:Dictionary,cottage:bool,farm:bool)->Dictionary:
	# Independent stable choices keep neighbouring homes from repeating a whole kit.
	var id:=str(row.id)
	var facades:=["lime_ivory","lime_sand","lime_sage","wood_logs","lime_rose","lime_ivory"]
	if farm:facades=["wood_smoke","wood_pine","wood_logs","fieldstone"]
	elif not cottage:facades=["wood_smoke","lime_ivory","fieldstone"]
	var wall:String=facades[posmod((id+"/wall").hash(),facades.size())]
	if row.get("manual_fields",[]).has("style"):wall=row.style
	var timber:bool=wall in ["wood_logs","wood_smoke","wood_pine"]
	var roofs:=["slate","shakes","clay_umber","clay"] if timber or farm else ["clay","clay_umber","slate","clay","zinc"]
	var cover:String=roofs[posmod((id+"/roof").hash(),roofs.size())]
	if row.roof=="flat":cover="zinc"
	return {"wall":wall,"cover":cover,"gable":["wood_smoke","wood_pine","lime_ivory"][posmod((id+"/gable").hash(),3)],
		"frame":cottage and not timber and posmod((id+"/frame").hash(),3)==0,
		"shutters":cottage and posmod((id+"/shutter").hash(),5)!=0,
		"hood":cottage and posmod((id+"/hood").hash(),3)==0}

# Paired pitched planes and solid bargeboards, in metres relative to the door.
static func porch_roof(cover:Material,wood:Material)->ArrayMesh:
	var top:=SurfaceTool.new();var rim:=SurfaceTool.new()
	for tool in [top,rim]:
		tool.begin(Mesh.PRIMITIVE_TRIANGLES);tool.set_smooth_group(-1)
	var left:=Vector3(-.94,0,0);var peak:=Vector3(0,.48,0);var right:=Vector3(.94,0,0)
	var front:=Vector3(0,-.055,1.0);var depth:=Vector3.DOWN*.095
	for slope in [[left,peak],[peak,right]]:
		var a:Vector3=slope[0];var b:Vector3=slope[1]
		quad(top,a,b,b+front,a+front)
		quad(rim,a+front,b+front,b+front+depth,a+front+depth)
		quad(rim,a+depth,b+depth,b+front+depth,a+front+depth)
	for p in [left,right]:
		quad(rim,p,p+front,p+front+depth,p+depth)
	top.generate_normals();top.generate_tangents();top.set_material(cover)
	var mesh:=top.commit()
	rim.generate_normals();rim.generate_tangents();rim.set_material(wood)
	return rim.commit(mesh)

static func quad(tool:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,d:Vector3):
	for i in [0,1,2,0,2,3]:
		tool.set_uv([Vector2.ZERO,Vector2(.6,0),Vector2(.6,.65),Vector2(0,.65)][i])
		tool.add_vertex([a,b,c,d][i])
