shader_type spatial;
global uniform float islak;
uniform float kaba=.6; uniform float metal=0.; uniform float isima=0.; uniform vec3 boya:source_color=vec3(1.);
varying float yk;
void vertex(){ yk=clamp((MODEL_MATRIX*vec4(NORMAL,0.0)).y,0.,1.); }
void fragment(){ vec3 t=COLOR.rgb*1.3; ALBEDO=t*t*boya*mix(1.,.7,islak*yk); ROUGHNESS=mix(kaba,.25,islak*yk*.8); METALLIC=metal; EMISSION=t*t*isima; }
