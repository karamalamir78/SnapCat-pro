// Flutter fragment shader: 8x8 color lookup table.
#include <flutter/runtime_effect.glsl>

uniform sampler2D uImage;
uniform sampler2D uLut;
uniform vec2 uResolution;
uniform float uStrength;

vec3 applyLut(vec3 color, vec2 lutSize) {
  float tiles = lutSize.x / lutSize.y;
  float tile = 1.0 / tiles;
  color = clamp(color, 0.0, 1.0);
  float blueIndex = color.b * (tiles - 1.0);
  float blue0 = floor(blueIndex);
  float blue1 = min(blue0 + 1.0, tiles - 1.0);
  float blendBlue = blueIndex - blue0;
  vec2 uv0 = vec2(
    tile * (0.5 + color.r * (tiles - 1.0)) + tile * blue0,
    tile * (0.5 + color.g * (tiles - 1.0))
  );
  vec2 uv1 = vec2(
    tile * (0.5 + color.r * (tiles - 1.0)) + tile * blue1,
    tile * (0.5 + color.g * (tiles - 1.0))
  );
  return mix(texture(uLut, uv0).rgb, texture(uLut, uv1).rgb, blendBlue);
}

out vec4 fragColor;

void main() {
  vec2 uv = FlutterFragCoord().xy / uResolution;
  vec4 source = texture(uImage, uv);
  vec3 graded = applyLut(source.rgb, vec2(512.0, 64.0));
  fragColor = vec4(mix(source.rgb, graded, uStrength), source.a);
}
