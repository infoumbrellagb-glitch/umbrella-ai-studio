shader_type spatial;
global uniform float islak;
uniform sampler2D doku : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_d : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D orm : filter_linear_mipmap, repeat_enable;
uniform float kaba = 1.0;
uniform float metal = 0.0;
uniform float yatay_islak = 0.0; // yol yüzeyleri: su birikintisi
global uniform float gece;
uniform sampler2D lamba : filter_linear, repeat_disable;
varying float yukari; varying vec3 dn;
varying vec3 dp;
void vertex(){ dn=(MODEL_MATRIX*vec4(NORMAL,0.0)).xyz; yukari=dn.y; dp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
vec3 lambaisik(vec3 p,vec3 n){ vec2 u=(p.xz+n.xz*.8+380.)/760.; float e=texture(lamba,u).r*1.6; return vec3(1.,.62,.27)*e*gece*mix(.62,1.,clamp(n.y,0.,1.))*smoothstep(10.,5.,p.y)*step(-.2,n.y)*1.15; }
void fragment(){
	vec3 c=texture(doku,UV).rgb; vec3 t=COLOR.rgb*1.3; vec3 o=texture(orm,UV).rgb;
	c*=t*t; // tonlar sRGB'ye yakın
	float w=islak*clamp(yukari,0.0,1.0); float b=0.0;
	if(yatay_islak>0.5){ float g=sin(dp.x*.31+sin(dp.z*.17)*2.0)*sin(dp.z*.27+sin(dp.x*.13)*2.0); b=smoothstep(.25,.6,g+(0.6-o.g)*.6)*w; }
	ALBEDO=c*mix(1.0,.55,w)*mix(1.0,.6,b);
	ROUGHNESS=mix(clamp(o.g*kaba,.05,1.0),.32,w*.8); ROUGHNESS=mix(ROUGHNESS,.03,b);
	METALLIC=metal*o.b; AO=o.r; AO_LIGHT_AFFECT=.35; SPECULAR=.45;
	EMISSION=ALBEDO*o.r*lambaisik(dp,dn);
	NORMAL_MAP=texture(normal_d,UV).rgb; NORMAL_MAP_DEPTH=mix(1.0,.05,b);
}
