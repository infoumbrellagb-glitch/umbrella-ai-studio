shader_type spatial;
global uniform float islak;
uniform float kaba=.6; uniform float metal=0.; uniform float isima=0.; uniform vec3 boya:source_color=vec3(1.);
global uniform float gece;
uniform sampler2D lamba : filter_linear, repeat_disable;
varying float yk; varying vec3 dn; varying vec3 dp;
void vertex(){ dn=(MODEL_MATRIX*vec4(NORMAL,0.0)).xyz; dp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; yk=clamp(dn.y,0.,1.); }
vec3 lambaisik(vec3 p,vec3 n){ vec2 u=(p.xz+n.xz*.8+380.)/760.; float e=texture(lamba,u).r*1.6; return vec3(1.,.62,.27)*e*gece*mix(.62,1.,clamp(n.y,0.,1.))*smoothstep(10.,5.,p.y)*step(-.2,n.y)*1.15; }
void fragment(){ vec3 t=COLOR.rgb*1.3; ALBEDO=t*t*boya*mix(1.,.7,islak*yk); ROUGHNESS=mix(kaba,.25,islak*yk*.8); METALLIC=metal; EMISSION=t*t*isima+ALBEDO*lambaisik(dp,dn); }
