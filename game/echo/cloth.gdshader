shader_type spatial;
render_mode cull_disabled;
void vertex(){
 VERTEX.x+=sin(TIME*1.72+VERTEX.z*6.+VERTEX.x*3.)*.046*(1.-smoothstep(.02,1.3,VERTEX.y));
}
void fragment(){
 vec3 c=COLOR.rgb;
 ALBEDO=c*(.96+.04*sin(FRAGCOORD.y*2.));
 EMISSION=c*smoothstep(.15,.55,c.r)*.48;
 ROUGHNESS=.72;
}
