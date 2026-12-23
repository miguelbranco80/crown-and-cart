shader_type spatial;
render_mode blend_mix,unshaded,cull_disabled,depth_draw_never,fog_disabled;
uniform sampler2D grain:repeat_enable,filter_linear_mipmap;
varying vec4 paint;
varying vec4 state;
void vertex(){
	paint=COLOR;
	state=INSTANCE_CUSTOM;
}
void fragment(){
	vec2 p=(UV-0.5)*2.;
	float r=dot(p,p);
	float a=1.-smoothstep(.04,1.,r);
	vec3 c=paint.rgb;
	if (state.x>0.5) {
		float t=state.y;
		vec2 uv=p*0.18+vec2(state.z,t*0.26);
		float density=texture(grain,uv).r*0.66+0.34*texture(grain,uv*2.81+vec2(.0,t*0.12)).r;
		a*=smoothstep(.20,.65,density+.15-.24*r);
		c*=.78+0.31*density-.092*p.y;
	}
	ALBEDO=c;
	ALPHA=paint.a*a;
}
