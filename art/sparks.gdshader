shader_type spatial;
render_mode blend_add,unshaded,cull_disabled,depth_draw_never,fog_disabled;
varying vec4 paint;
varying float star;
void vertex(){
	paint=COLOR;
	star=INSTANCE_CUSTOM.x;
}
void fragment(){
	vec2 uv=abs(UV-0.5)*2.;
	float dist=length(uv);
	float halo=1.-smoothstep(.0,1.,dist);
	float streak=max(0.,1.-min(uv.x,uv.y)*19.)*halo;
	float a=halo*halo*(.48+.52*halo)+star*streak*.82;
	ALBEDO=paint.rgb;
	ALPHA=min(1.,a)*paint.a;
}
