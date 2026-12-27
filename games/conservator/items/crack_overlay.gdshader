shader_type canvas_item;
// Draws crack shapes stamped by ShapeMask as they were drawn, recolored to
// the item's crack color. Reads the stamp layer's color as well as its alpha:
// - dark, solid parts are the crack itself, filled with crack_color times the
//   overlay texture (e.g. the ground texture, for cream cracks);
// - dark, soft parts (drop shadows on raised cracks) darken the paint;
// - light parts (highlights on raised cracks) lighten it.
// For craquelure, cupped cracking, and flaking paint.
// Severity sets how many shapes ShapeMask places, and partly their opacity.

#include "res://games/conservator/items/condition_mask.gdshaderinc"

// Set by ItemView from the item's crack_color, so every crack-style
// condition on one item matches.
uniform vec3 crack_color : source_color = vec3(0.16, 0.12, 0.09);
// Dark pixels less opaque than this are shadow, not crack. For shapes drawn
// with a drop shadow; 0 treats every dark pixel as crack.
uniform float shadow_below_alpha : hint_range(0.0, 1.0) = 0.0;
uniform float shadow_strength : hint_range(0.0, 1.0) = 0.6;
uniform float highlight_strength : hint_range(0.0, 1.0) = 0.4;
// How much severity also scales opacity (0 = number of shapes only).
uniform float severity_opacity : hint_range(0.0, 1.0) = 0.3;

void fragment() {
	vec4 stamp = texture(mask_texture, UV * mask_tile_count + mask_offset);
	float lightness = dot(stamp.rgb, vec3(0.299, 0.587, 0.114));
	float dark = stamp.a * (1.0 - lightness);
	float solid_share = shadow_below_alpha <= 0.0 ? 1.0
			: smoothstep(shadow_below_alpha - 0.15, shadow_below_alpha + 0.15, stamp.a);
	float solid = dark * solid_share;
	float shadow = (dark - solid) * shadow_strength;
	float highlight = stamp.a * lightness * highlight_strength;

	vec3 fill = sample_overlay(UV).rgb * crack_color;
	// Shadow adds black, so it adds weight but no color.
	vec3 color = (fill * solid + vec3(highlight)) / max(solid + shadow + highlight, 0.0001);
	float alpha = 1.0 - (1.0 - solid) * (1.0 - shadow) * (1.0 - highlight);
	float opacity = step(0.001, severity) * mix(1.0, severity, severity_opacity);
	COLOR = vec4(color, alpha * opacity);
}
