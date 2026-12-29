shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform float strength=.3;
uniform float motion=1.;
varying vec3 p;
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec2 uv=UV-.5;
 float t=TIME*.21*motion;
 float w=sin(p.x*.62+t)+.46*cos(1.74*p.z-t)+.37*sin(2.2*(p.x+p.z)+t);
 float v=1.-smoothstep(.0,.52,length(uv+vec2(.08*w,.04*w)));
 ALBEDO=mix(vec3(.31,.58,.64),vec3(.66,.57,.86),.5+.25*w);
 ALPHA=v*strength*(.41+.12*w);
}
