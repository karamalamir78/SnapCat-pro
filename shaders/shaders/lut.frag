// فلتر لوني عبر LUT (شبكة 8x8) — لفلاتر "Ins style" مثل BeautyCamera
#include <flutter/runtime_effect.glsl>

uniform sampler2D uImage;   // slot 0 (تلقائي)
uniform sampler2D uLut;     // slot 1 (setImage)
uniform vec2  uResolution;
uniform float uStrength;    // 0..1

vec3 applyLut(vec3 c, vec2 lutSize) {
  float tiles = lutSize.x / lutSize.y;   // 8
  float tile  = 1.0 / tiles;
  c = clamp(c, 0.0, 1.0);
  float bIdx = c.b * (tiles - 1.0);
  float b0 = floor(bIdx), b1 = min(b0 + 1.0, tiles - 1.0);
  float fb = bIdx - b0;
  vec2 uv0 = vec2(tile * (0.5 + c.r * (tiles - 1.0)) + tile * b0,
                  tile * (0.5 + c.g * (tiles - 1.0)));
  vec2 uv1 = vec2(tile * (0.5 + c.r * (tiles - 1.0)) + tile * b1,
                  tile * (0.5 + c.g * (tiles - 1.0)));
  return mix(sample(uLut, uv0).rgb, sample(uLut, uv1).rgb, fb);
}

vec4 main(vec2 fragCoord) {
  vec2 uv = fragCoord / uResolution;
  vec4 c = sample(uImage, uv);
  vec3 graded = applyLut(c.rgb, vec2(512.0, 64.0));
  return vec4(mix(c.rgb, graded, uStrength), c.a);
}
