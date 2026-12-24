shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_never;
uniform sampler2D elevation : repeat_disable, filter_nearest;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform vec2 origin;
uniform float resolution;
varying vec2 at;
varying vec3 shade;
varying float fade;
varying float wood;
#include "res://art/ground.gdshaderinc"

// Displace the lip in world space. The central hollow darkens the ground
// without pushing the walkable terrain or the actor contacts underground.
void vertex(){
	vec3 w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	at=w.xz;
	wood=INSTANCE_CUSTOM.x;
	fade=COLOR.a;
	shade=COLOR.rgb;
	vec2 p=(UV-.5)*2.;
	float edge=textureLod(grain,at*.576,0.).r;
	float d=length(p)+.23*(edge-.5);
	float rim=1.-smoothstep(.02,.23,abs(d-.57));
	float lift=rim*(.028+.104*edge)*(1.-wood);
	w.y=ground(at)+.019+fade*lift;
	vec3 normal=normalize(cross(MODEL_MATRIX[2].xyz,MODEL_MATRIX[0].xyz));
	normal.xz+=normalize(w.xz-MODEL_MATRIX[3].xz+vec2(.001))*clamp(6.*(d-.57),-.71,.47)*rim*(1.-wood);
	NORMAL=normalize(transpose(mat3(MODEL_MATRIX))*normal);
	POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(w,1.);
}

void fragment(){
	vec2 p=(UV-.5)*2.;
	float n=texture(grain,at*.487).r;
	float grit=texture(grain,at*2.61).r;
	float fine=texture(grain,at*6.41).r;
	float r=length(p)+.35*(n-.5)+.274*(grit-.5);
	float lip=(1.-smoothstep(0.,.19,abs(r-.57)))*(1.-wood);
	float core=mix(.711,1.,smoothstep(.15,.6,r));
	float halo=1.-smoothstep(.54,1.,r);
	float flecks=smoothstep(.646,.742,fine*.61+grit*.39)*(1.-smoothstep(.8,1.,length(p)));
	ALBEDO=shade*(.61+.76*grit+.44*fine)*core+vec3(.18,.123,.07)*lip;
	ROUGHNESS=.96;
	SPECULAR=.03;
	ALPHA=fade*max(halo*(.76+.186*n),flecks*.683);
}
