// Flutter fragment shader for skin-aware smoothing and subtle enhancement.
#include <flutter/runtime_effect.glsl>

uniform sampler2D uImage;
uniform vec2 uResolution;
uniform float uSmooth;
uniform float uWhiten;
uniform float uSharpen;
uniform float uIntensity;

vec4 readImage(vec2 uv) { return texture(uImage, uv); }

float isSkin(vec3 rgb) {
  float y = dot(rgb, vec3(0.299, 0.587, 0.114));
  float cb = 0.5 - 0.168736 * rgb.r - 0.331264 * rgb.g + 0.5 * rgb.b;
  float cr = 0.5 + 0.5 * rgb.r - 0.418688 * rgb.g - 0.081312 * rgb.b;
  float inRange = step(0.33, cb) * step(cb, 0.48) *
      step(0.42, cr) * step(cr, 0.60);
  return inRange * smoothstep(0.25, 0.75, y);
}

out vec4 fragColor;

void main() {
  vec2 uv = FlutterFragCoord().xy / uResolution;
  vec4 source = readImage(uv);
  float px = 1.0 / uResolution.x;
  float skin = isSkin(source.rgb) * uSmooth;

  vec3 sum = source.rgb;
  float weightSum = 1.0;
  for (int i = -1; i <= 1; i++) {
    for (int j = -1; j <= 1; j++) {
      if (i == 0 && j == 0) continue;
      vec2 offset = vec2(float(i), float(j)) * px * 2.0;
      vec3 neighbor = readImage(uv + offset).rgb;
      float spatial = exp(-float(i * i + j * j) / 2.0);
      float rangeWeight = exp(-dot(neighbor - source.rgb, neighbor - source.rgb) / 0.02);
      float weight = spatial * rangeWeight;
      sum += neighbor * weight;
      weightSum += weight;
    }
  }

  vec3 smoothed = sum / weightSum;
  vec3 color = mix(source.rgb, smoothed, skin);
  color = mix(color, color * 1.12 + vec3(0.045), uWhiten);
  float luminance = dot(color, vec3(0.299, 0.587, 0.114));
  color = mix(vec3(luminance), color, 1.06);

  vec3 blur = (
    readImage(uv + vec2(px, 0.0)).rgb +
    readImage(uv - vec2(px, 0.0)).rgb +
    readImage(uv + vec2(0.0, px)).rgb +
    readImage(uv - vec2(0.0, px)).rgb
  ) * 0.25;
  color += (source.rgb - blur) * uSharpen * (1.0 - skin);

  fragColor = vec4(mix(source.rgb, color, uIntensity), source.a);
}
