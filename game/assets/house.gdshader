shader_type spatial;
render_mode cull_disabled, diffuse_burley;
global uniform float v4_season;
global uniform float v4_wet;
uniform sampler2D skin:source_color,filter_linear_mipmap,repeat_enable;
uniform vec4 tint:source_color=vec4(1.0);
uniform bool snow_collect=false;
varying float upward;
void vertex(){upward=clamp(normalize(mat3(MODEL_MATRIX)*NORMAL).y,0.,1.);}
void fragment(){
    vec3 c=texture(skin,UV).rgb*tint.rgb;
    if(v4_season>2.5 && snow_collect){
        float snow=smoothstep(.22,.75,upward)*(.78+.14*sin(UV.x*18.+sin(UV.y*19.)));
        c=mix(c,vec3(.86,.91,.92),snow);
    }
    ALBEDO=c*(1.-v4_wet*.16);
    ROUGHNESS=.94-v4_wet*.29;
}
