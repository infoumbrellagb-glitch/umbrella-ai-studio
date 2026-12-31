shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;
global uniform float islak;
uniform sampler2D doku:source_color,filter_linear_mipmap,repeat_disable; uniform float salla=1.;
global uniform float gece;
uniform sampler2D lamba : filter_linear, repeat_disable;
varying vec3 dp;
void vertex(){ vec3 w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; dp=w; VERTEX.x+=sin(TIME*1.3+w.x*.6+w.z)*.035*salla; VERTEX.z+=cos(TIME*1.1+w.z*.7)*.03*salla; }
void fragment(){ vec4 t=texture(doku,UV); ALPHA=t.a; ALPHA_SCISSOR_THRESHOLD=.45; vec3 k=COLOR.rgb*1.3; ALBEDO=t.rgb*k*k; EMISSION=ALBEDO*vec3(1.,.62,.27)*texture(lamba,(dp.xz+380.)/760.).r*gece; ROUGHNESS=mix(.85,.4,islak); BACKLIGHT=vec3(.12,.16,.04)*salla; NORMAL=normalize(mix(NORMAL,vec3(0.,.3,1.),.3)); }
