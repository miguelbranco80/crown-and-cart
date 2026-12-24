shader_type canvas_item;
render_mode unshaded;
uniform sampler2D screen:hint_screen_texture,repeat_disable,filter_linear_mipmap;
uniform bool cover=true;
uniform bool bloom=true;
void fragment(){
	vec2 p=SCREEN_UV;
	vec3 c=textureLod(screen,p,0.).rgb;
	if(bloom){
		vec3 haze=textureLod(screen,p,2.7).rgb*.56+textureLod(screen,p,4.7).rgb*.44;
		c+=max(vec3(.0),haze-vec3(.65,.63,.57))*(cover?.36:.16);
	}
	// Cool the shadows and roll off the high end of sunlit stone.
	float l=dot(c,vec3(.269,.594,.137));
	c=mix(vec3(l),c,cover?1.02:.966);
	c=c*vec3(1.03,1.,.965)+vec3(.005,.019,.044)*(1.-l);
	c=1.-pow(max(vec3(0.),1.-c),vec3(1.021));
	if (cover){
		float d=length((p-vec2(.326,.50))*vec2(1.58,.865));
		float dim=max(1.-smoothstep(.0,.303,p.y),smoothstep(.857,1.,p.y)*.316);
		float flare=1.-smoothstep(.0,.157,length((p-vec2(.51,.32))*vec2(1.77,1.)));
		c+=vec3(.18,.092,.036)*flare;
		c*=1.-.45*smoothstep(.296,.686,d);
		c=mix(c,vec3(.021,.046,.086),dim*.89);
	} else {
		float d=length((p-vec2(.394,.51))*vec2(1.44,1.));
		c*=1.-.152*smoothstep(.32,.758,d);
	}
	COLOR=vec4(c,1.);
}
