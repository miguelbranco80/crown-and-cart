shader_type sky;
render_mode use_debanding;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform vec3 toward_sun;
uniform vec3 air : source_color;
uniform float golden;
uniform float night;
uniform float cloud_cover;
uniform float seconds;

float noise_at(vec2 p) {
	return textureLod(grain, p, 0.).r;
}

// Sample in world directions so the clouds and the two distant ridgelines
// stay anchored when the camera turns. The ridges are beyond the play area.
void sky() {
	vec3 ray = normalize(EYEDIR);
	vec2 bearing = normalize(ray.xz + vec2(.00001));
	float h = ray.y;
	float light = clamp(dot(ray,toward_sun),0.,1.);
	vec3 zenith = mix(vec3(.115,.323,.621), vec3(.229,.246,.474), golden);
	zenith = mix(zenith,vec3(.025,.045,.153),night);
	float high = smoothstep(-.01,.286,h);
	vec3 c = mix(air,zenith,high);
	c += (1.-night)*vec3(.54,.316,.122)*pow(light,19.);
	vec2 uv = ray.xz/max(.165,h+.165)*.044 + seconds*vec2(.00046,.00087);
	float wide = noise_at(uv);
	float detail = noise_at(uv*3.61+wide*.053);
	float cloud = wide*.69+detail*.23+.08*noise_at(uv*11.+detail*.028);
	float cover = smoothstep(.451,.648,cloud+.245*cloud_cover)*smoothstep(-.036,.037,h);
	vec3 silver = mix(vec3(1.,.976,.903),vec3(.977,.577,.286),golden);
	silver = mix(silver,vec3(.374,.401,.566),night);
	vec3 base = mix(silver*.7,air*.86,.4);
	c = mix(c,mix(silver,base,smoothstep(.44,.774,cloud)+.261*cloud_cover),cover*.88);
	c += (1.-night)*vec3(.75,.622,.342)*(1.-cover*.91)*(pow(light,265.)+.9*smoothstep(.99948,.99965,light));

	float ridge = .003+.083*(noise_at(bearing*.161)-.31)+.014*(noise_at(bearing*.662)-.5);
	float far = 1.-smoothstep(ridge-.003,ridge+.003,h);
	c = mix(c,air*vec3(.71,.85,.94),far);
	ridge = -.007+.063*(noise_at(bearing*.238)-.345)+.006*(noise_at(bearing*.78)-.5);
	float near = 1.-smoothstep(ridge-.003,ridge+.003,h);
	c = mix(c,air*vec3(.544,.649,.753),near);
	COLOR = mix(air,c,smoothstep(-.096,-.016,h));
}
