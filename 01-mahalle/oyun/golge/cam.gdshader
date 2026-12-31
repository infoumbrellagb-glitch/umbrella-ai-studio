shader_type spatial;
render_mode specular_schlick_ggx;
global uniform float gece;
float r(vec2 p){ return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453); }
varying float tohum; varying vec3 dp;
void vertex(){ tohum=COLOR.r; dp=VERTEX; }
void fragment(){
	// vitrin/pencere: perde + içerde ışık
	float s=fract(tohum*17.3+.13); float per=step(.35,s)*smoothstep(.0,.05,abs(UV.x-.6)-.12*fract(tohum*7.)); vec3 pr=mix(vec3(.62,.58,.5),vec3(.35,.3,.32),fract(tohum*31.));
	float kiv=.75+.25*sin(UV.x*70.+sin(UV.y*3.)*1.5); vec3 ic=vec3(.035,.04,.05)*(1.+UV.y*.4); ALBEDO=mix(ic,pr*kiv*.35,per*.9);
	ROUGHNESS=.06; METALLIC=0.; SPECULAR=.7;
	float ya=step(fract(tohum*53.7),.42)*gece; vec3 ren=mix(vec3(1.,.66,.32),vec3(.85,.92,1.),step(.8,fract(tohum*91.)));
	EMISSION=ren*ya*(per>.5?.55*kiv:1.1)*(1.-.35*UV.y);
}
