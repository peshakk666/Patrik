shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add, shadows_disabled;
void fragment(){
 float fade=smoothstep(.0,.45,UV.x)*smoothstep(1.,.55,UV.x)*sin(UV.y*3.14159);
 ALBEDO=vec3(.39,.65,.79);
 ALPHA=.115*fade*(.84+.16*sin(TIME*.48+UV.y*5.));
}
