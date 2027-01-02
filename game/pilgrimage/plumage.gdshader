shader_type spatial;
render_mode diffuse_burley;
uniform vec3 pigment : source_color;
uniform bool iridescent;
void fragment() {
	float angle=clamp(dot(NORMAL,VIEW),0.,1.);
	float edge=pow(1.-angle,2.4);
	// Overlapping scallops anchored to the bird. Fade before subpixel detail.
	vec2 p=UV*vec2(12.,7.);
	float size=fwidth(p.y)+fwidth(p.x);
	p.x+=.5*mod(floor(p.y),2.);
	vec2 cell=fract(p)-.5;
	float curve=cell.y+1.43*cell.x*cell.x;
	float barb=smoothstep(.22,.48,curve)*(1.-smoothstep(.45,.58,curve));
	float detail=1.-smoothstep(.23,.94,size);
	vec3 base=pigment*(.91+.14*(1.-UV.y)-.23*barb*detail);
	vec3 sheen=iridescent?vec3(.09,.46,.49):vec3(1.,.51,.19);
	ALBEDO=mix(base,sheen,edge*(iridescent?.38:.12));
	ROUGHNESS=iridescent?.44:.75;
	SPECULAR=iridescent?.48:.23;
	EMISSION=.056*base+sheen*.145*edge;
}
