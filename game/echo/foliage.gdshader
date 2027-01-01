shader_type spatial;
render_mode cull_disabled;
uniform vec3 observer=vec3(0.,-800.,0.);
uniform float force=.17;
uniform int calendar=1;
uniform float dew;
uniform sampler2D veins : filter_linear_mipmap,repeat_enable;
varying vec3 pos;
void vertex(){
 vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 VERTEX.x+=sin(TIME*1.4+p.x*.45+p.z*.61)*force*smoothstep(0.,3.,VERTEX.y);
 vec2 outward=p.xz-observer.xz;
 float brush=1.-smoothstep(.0,.84,length(outward));
 VERTEX.xz+=outward*brush*.63*smoothstep(.03,.44,VERTEX.y);
 pos=p;
}
void fragment(){
 vec3 ray=normalize(INV_VIEW_MATRIX[2].xyz);
 vec3 eye=pos-observer;
 float distance_from_player=length(cross(eye,ray));
 if(length(observer.xz)<9. && dot(pos-vec3(.5,1.1,1.),ray)>0.) {distance_from_player=min(distance_from_player,length(cross(pos-vec3(.5,1.1,1.),ray))*.64);}
 float grain=fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711,.00583))));
 if(eye.y>1.3 && dot(ray,eye)>4. && length(eye)<42. && grain>smoothstep(1.7,5.1,distance_from_player))discard;
 if(dot(ray,eye)>0. && length(eye)<64. && grain>smoothstep(1.64,3.8,distance_from_player))discard;
 vec3 leaf=sqrt(max(COLOR.rgb,vec3(0.)))*vec3(.69,.85,.77);
 vec3 marbling=texture(veins,pos.xz*.19+pos.y*.096).rgb;
 leaf*=mix(vec3(.84,.78,1.08),vec3(1.13,1.19,.69),marbling.r)*(.84+.31*marbling.g);
 float crest=smoothstep(-116.,-39.,pos.y);
 leaf*=mix(vec3(.81,1.07,1.1),vec3(1.11,1.03,.82),crest);
 if(calendar==0) leaf*=vec3(1.12,1.19,.86);
 if(calendar==2) leaf=mix(leaf,vec3(.68,.21+.27*marbling.g,.076),smoothstep(.2,.7,marbling.r)*.83);
 if(calendar==3) leaf=mix(leaf*vec3(.7,.82,.94),vec3(.81,.85,.93),.55*marbling.r+.24);
 ALBEDO=leaf*(FRONT_FACING?1.:.87);
 EMISSION=leaf*.076;
 ROUGHNESS=.89-.48*dew*smoothstep(.36,.67,marbling.r);
 if(!FRONT_FACING){NORMAL=-NORMAL;}
}
