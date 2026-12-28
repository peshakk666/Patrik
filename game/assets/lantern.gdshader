shader_type spatial;
render_mode diffuse_burley;
global uniform float v4_dark;
void fragment(){
    ALBEDO=vec3(.90,.64,.27);
    float flicker=.95+.05*sin(TIME*3.1+VERTEX.x*.3+VERTEX.z*.4);
    EMISSION=vec3(1.,.55,.18)*mix(.05,1.9,clamp(v4_dark,0.,1.))*flicker;
    ROUGHNESS=.38;
}
