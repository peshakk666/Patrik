shader_type spatial;
render_mode cull_disabled;
uniform sampler2D bark:source_color,filter_linear_mipmap,repeat_enable;
uniform vec3 observer=vec3(0.,-800.,0.);
uniform float wet;
uniform bool birch;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec3 to_eye=normalize(INV_VIEW_MATRIX[2].xyz);
 vec3 delta=world-observer;
 if(dot(delta,to_eye)>.32 && length(delta)<48. && length(cross(delta,to_eye))<1.38) discard;
 vec2 p=vec2(dot(world.xz,vec2(.72,.54)),world.y*.34);
 vec3 sample_bark=texture(bark,p).rgb;
 float moss=(1.-smoothstep(.0,.11,sample_bark.g))*.42;
 vec3 tint=mix(vec3(.76,.64,.59),vec3(.39,.66,.42),moss);
 vec3 wood=sample_bark*tint*1.29;
 if(birch)wood=mix(vec3(.18,.16,.13),vec3(.76,.74,.66),smoothstep(.02,.07,texture(bark,p.yx*vec2(4.,.43)).r));
 ALBEDO=wood*(1.-wet*.18);
 ROUGHNESS=.89-wet*.39;
 if(!FRONT_FACING) NORMAL=-NORMAL;
}
