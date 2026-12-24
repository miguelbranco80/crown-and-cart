shader_type spatial;
render_mode cull_disabled;
uniform sampler2D grain:repeat_enable,filter_linear_mipmap;
varying vec3 pos;
void vertex(){pos=VERTEX;}
void fragment(){
	vec2 p=pos.xz;
	float broad=texture(grain,p*.051).r;
	float blades=texture(grain,p*.35).r;
	float sand=texture(grain,p*1.72).r;
	float g=.49*broad+.3*blades+.21*sand;
	vec3 field=mix(vec3(.155,.275,.114),vec3(.8,.71,.216),smoothstep(.28,.73,g));
	vec3 path=mix(vec3(.375,.203,.108),vec3(.904,.713,.39),sand*.54+blades*.46);
	float r=COLOR.r+g*.49-.26;
	path*=1.-.15*smoothstep(.0,.14,.139-abs(r-.716));
	ALBEDO=mix(field,path,smoothstep(.29,.55,r))*(.76+.43*sand);
	ROUGHNESS=.92;
}
