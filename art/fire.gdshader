shader_type spatial;
render_mode blend_mix,unshaded,cull_disabled,depth_draw_never,fog_disabled;
uniform sampler2D grain:repeat_enable,filter_linear_mipmap;
varying vec4 state;
void vertex(){
	state=INSTANCE_CUSTOM;
}
void fragment(){
	vec2 p=UV;
	p.x+=.2*(1.-p.y)*(texture(grain,vec2(.3*p.y+state.z,state.x*.97)).r-.4);
	float cap=pow(1.-p.y,1.56);
	float h=texture(grain,p*vec2(.35,.3)+vec2(state.z,state.x)).r;
	float tip=texture(grain,p*vec2(.37,.72)+vec2(state.z,state.x*1.7)).r;
	float fuel=1.-abs(p.x-.5)*2.3-cap+1.1*(h-.54)+.57*(tip-.5);
	vec3 red=vec3(1.,.18,.018);
	vec3 orange=vec3(1.,.64,.058);
	vec3 ember=mix(red,orange,smoothstep(.02,.44,fuel));
	ALBEDO=mix(ember,vec3(1.,.99,.71),smoothstep(.39,.79,fuel));
	ALPHA=smoothstep(.0,.21,fuel)*smoothstep(.0,.36,p.y)*(1.-smoothstep(.82,1.,p.y));
}
