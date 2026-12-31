shader_type sky;
uniform vec3 ust:source_color=vec3(.13,.32,.68); uniform vec3 ufuk:source_color=vec3(.72,.8,.88); uniform vec3 zemin:source_color=vec3(.2,.19,.18); uniform vec3 gunrenk:source_color=vec3(1.,.9,.7);
uniform vec3 gunyon=vec3(0.,1.,0.); uniform float bulut=.35; uniform float gece_o=0.; uniform float kayma=0.;
float h(vec2 p){ return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float n(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f); return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y); }
float fb(vec2 p){ return n(p)*.5+n(p*2.03+7.)*.26+n(p*4.1+3.)*.14+n(p*8.3)*.1; }
void sky(){
	vec3 d=EYEDIR; float y=d.y; vec3 c=mix(ufuk,ust,pow(clamp(y,0.,1.),.45)); float g=max(dot(d,gunyon),0.);
	c+=gunrenk*(pow(g,6.)*.18+pow(g,64.)*.35); if(!AT_CUBEMAP_PASS) c+=gunrenk*smoothstep(.9994,.9997,g)*8.*(1.-bulut);
	if(y>.01){ vec2 p=d.xz/(y+.12)*1.1+kayma; float b=smoothstep(.62-bulut*.5,.95-bulut*.35,fb(p)); vec3 bc=mix(mix(ufuk,vec3(1.),.45*(1.-gece_o))*(.95-bulut*.35),gunrenk,pow(g,4.)*.3)*mix(1.,.35,gece_o); c=mix(c,bc,b*smoothstep(.01,.2,y)*.85);
		if(gece_o>.3&&!AT_CUBEMAP_PASS){ vec2 q=floor(d.xz/(y+.4)*190.); float s=step(.9965,h(q)); c+=vec3(s*h(q+3.)*(1.-b)*gece_o*.7); } }
	else c=mix(ufuk*.7,zemin,smoothstep(0.,-.15,y));
	COLOR=c;
}
