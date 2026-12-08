shader_type canvas_item;

uniform vec4 shadow_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float shadow_amount : hint_range(0.0, 1.0) = 0.7;

void fragment() {
	COLOR.rgb = mix(COLOR.rgb, shadow_color.rgb, shadow_amount);
	COLOR.a *= mix(1.0, shadow_color.a, shadow_amount);
}