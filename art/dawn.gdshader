shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled,depth_draw_never;
uniform sampler2D grain:repeat_enable,filter_linear_mipmap;
uniform float seconds;
varying vec3 pos;
void vertex(){pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	vec2 q=normalize(pos-CAMERA_POSITION_WORLD).xy;
	float height=smoothstep(-.04,.27,q.y);
	vec3 c=mix(vec3(.99,.662,.403),vec3(.17,.325,.51),height);
	c+=vec3(.19,.21,.12)*(1.-smoothstep(.0,.17,abs(q.y-.06)));
	vec2 uv=vec2(q.x*.35,q.y*.77)+vec2(seconds*.0008,0.);
	float a=texture(grain,uv).r;
	float b=texture(grain,uv*vec2(3.6,4.)+a*.024).r;
	float d=texture(grain,uv*vec2(9.,10.)+.02*b).r;
	float vapor=.7*a+.23*b+.07*d;
	vec3 cloud=mix(vec3(1.,.854,.603),vec3(.45,.46,.55),smoothstep(.41,.75,vapor));
	c=mix(c,cloud,smoothstep(.385,.607,vapor)*.87);
	float light=length(q-vec2(.008,.106));
	c=mix(c,vec3(1.,.846,.427),.76*(1.-smoothstep(.0,.24,light)));
	c+=vec3(.88,.64,.27)*pow(1.-smoothstep(.0,.094,light),2.);
	c=mix(c,vec3(1.,1.,.87),1.-smoothstep(.022,.023,light));
	ALBEDO=c;
}
