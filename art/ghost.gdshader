shader_type spatial;
render_mode unshaded,depth_prepass_alpha,cull_disabled;
uniform bool valid=true;
uniform float seconds;
varying float h;
void vertex(){
	h=VERTEX.y;
}
void fragment(){
	float edge=pow(1.-abs(dot(NORMAL,VIEW)),2.);
	vec3 c=valid ? vec3(.22,1.,.73) : vec3(1.,.24,.135);
	float shimmer=.14*smoothstep(.5,.90,sin(h*8.-seconds*3.7));
	ALBEDO=mix(c*vec3(.43,.53,.64),c,.43+edge*.66+shimmer);
	ALPHA=.49+edge*.31+shimmer;
}
