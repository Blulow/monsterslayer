shader_type canvas_item;

uniform vec2 center = vec2(0.5, 0.5);
uniform vec3 backColor = vec3(0.1, 0.1, 0.1);

instance uniform float progress: hint_range(0.0, 1.0) = 0.5;

uniform sampler2D from_texture : source_color;
uniform sampler2D to_texture : source_color;

void fragment() {
	float distance = length(UV.xy - center);
  float radius = sqrt(8.0) * abs(progress - 0.5);
  
  if (distance > radius) {
    COLOR = vec4(backColor, 1.0);
  }
  else {
    if (progress < 0.5) COLOR = texture(from_texture, UV);
    else COLOR = texture(to_texture, UV);
  }
}