extends WorldEnvironment
var sun=DirectionalLight3D.new()
var moon=DirectionalLight3D.new()
var sky_mat=ShaderMaterial.new()
var mode=3
const MODES=["Mystické svítání","Zamlžený den","Zlatý soumrak","Fialový soumrak","Měsíční noc","Hluboká mlha","Magická noc"]
const PALETTE=[
 ["e3a589","575981","bac0d9","ffc292",.47,.007,.5],
 ["9faebd","546787","c2d4d7","c7e0f9",.81,.01,.14],
 ["f5af67","604175","d7b4bd","ffae55",.86,.006,.44],
 ["916a89","2a214a","9993d1","b6caff",.65,.0042,1.],
 ["666ca1","101728","8794c0","97b9ff",.52,.005,1.],
 ["8b95a9","383657","a8bdce","c6d3ec",.23,.032,.5],
 ["469393","231738","779fc8","76e6db",.61,.008,1.2]]
# Shared tone curve for both WorldEnvironments. Compatibility uses glow
# from the bright emitters only. Avoid washing out the road and snow.
static func grade(env:Environment):
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure=1.04
	env.glow_intensity=.44
	env.glow_strength=.84
	env.glow_bloom=.026
	env.glow_hdr_threshold=1.12
	env.adjustment_enabled=true
	env.adjustment_contrast=1.045
	env.adjustment_saturation=.94

func setup():
	var env=Environment.new()
	environment=env
	env.background_mode=Environment.BG_SKY
	sky_mat.shader=preload("res://echo/sky.gdshader")
	env.sky=Sky.new()
	env.sky.sky_material=sky_mat
	env.sky.process_mode=Sky.PROCESS_MODE_INCREMENTAL
	env.sky.radiance_size=Sky.RADIANCE_SIZE_32
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_energy=.57
	env.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
	env.fog_sky_affect=.07
	env.fog_height_density=.018
	env.fog_height=-5
	grade(env)
	sun.rotation_degrees=Vector3(-33,-136,0)
	sun.directional_shadow_max_distance=94
	sun.shadow_blur=1.14
	sun.shadow_bias=.027
	sun.shadow_normal_bias=.68
	add_child(sun)
	moon.rotation_degrees=Vector3(-22,62,0)
	moon.light_color=Color("9784be")
	moon.light_energy=.24
	add_child(moon)

func apply(options):
	mode=int(options.atmosphere)
	var row=PALETTE[mode]
	sky_mat.set_shader_parameter("horizon",Color(row[0]))
	sky_mat.set_shader_parameter("zenith",Color(row[1]))
	sky_mat.set_shader_parameter("night",row[6])
	sky_mat.set_shader_parameter("sun_axis",sun.transform.basis.z)
	sky_mat.set_shader_parameter("sunlight",Color(row[3]))
	environment.ambient_light_color=Color(row[2])
	environment.fog_enabled=options.fog and options.mist>0.
	environment.fog_density=row[5]
	environment.fog_light_color=Color(row[0]).lerp(Color(row[1]),.5)
	sun.light_color=Color(row[3])
	sun.light_energy=row[4]
	sun.shadow_enabled=options.shadows
	environment.glow_enabled=options.glow
