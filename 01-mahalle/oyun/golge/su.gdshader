shader_type spatial;
void fragment(){ vec3 w=(INV_VIEW_MATRIX*vec4(VERTEX,1.)).xyz; vec2 p=w.xz; float a=sin(p.x*.9+TIME)+sin(p.y*1.3-TIME*1.2+p.x*.4)+.6*sin((p.x+p.y)*2.7+TIME*2.); float b=cos(p.y*1.1+TIME*.9)+cos(p.x*1.5+TIME*.7-p.y*.5)+.6*cos((p.x-p.y)*2.3-TIME*1.7);
	ALBEDO=vec3(.035,.075,.07); ROUGHNESS=.07; METALLIC=.1; SPECULAR=.7; NORMAL=normalize((VIEW_MATRIX*vec4(a*.035,1.,b*.035,0.)).xyz); }
