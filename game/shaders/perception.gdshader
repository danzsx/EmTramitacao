shader_type canvas_item;
uniform sampler2D screen_texture : hint_screen_texture, filter_linear;
uniform float perception = 0.45;
uniform float dusk = 0.0;
void fragment() {
	vec2 uv = SCREEN_UV;
	vec3 c = texture(screen_texture,uv).rgb;
	float luma=dot(c,vec3(.26,.63,.11));
	float chroma=mix(.13,1.12,smoothstep(.05,.7,perception));
	c=mix(vec3(luma),c,chroma);
	c=mix(c, c*vec3(.66,.76,.91)+vec3(.025,.018,.05),dusk);
	float v=length((uv-vec2(.51,.49))*vec2(.92,1.0));
	c*=1.0-smoothstep(.32,.76,v)*.40;
	c+=vec3(.09,.048,.008)*max(0.,uv.x-uv.y*.36)*perception;
	COLOR=vec4(c,1.);
}
