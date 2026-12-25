// Flutter Fragment Shader (Impeller). يُستخدم عبر ImageFilter.shader بعد الالتقاط،
// ونفس المنطق يُترجم لـ GLES/Metal داخل الـ Plugin للبث المباشر.
uniform sampler2D uImage;
uniform vec2  uResolution;
uniform float uSmooth;    // 0..1 قوة التنعيم
uniform float uWhiten;    // 0..1 التفتيح
uniform float uSharpen;   // 0..1 حدّة العين/الشعر
uniform float uIntensity; // الشدة العامة

vec4 S(vec2 uv) { return sample(uImage, uv); }

// اختبار لون بشرة في YCbCr (يحمي العيون/الشفايف من التنعيم)
float isSkin(vec3 rgb) {
  float y = dot(rgb, vec3(0.299, 0.587, 0.114));
  float cb = 0.5 - 0.168736*rgb.r - 0.331264*rgb.g + 0.5*rgb.b;
  float cr = 0.5 + 0.5*rgb.r - 0.418688*rgb.g - 0.081312*rgb.b;
  float inRange = step(0.33, cb)*step(cb, 0.48) * step(0.42, cr)*step(cr, 0.60);
  return inRange * smoothstep(0.25, 0.75, y);
}

vec4 main(vec2 fragCoord) {
  vec2 uv = fragCoord / uResolution;
  vec4 c = S(uv);
  float px = 1.0 / uResolution.x;
  float skin = isSkin(c.rgb) * uSmooth;

  // نواة ثنائية الجانب 9-tap: وزن مكاني Gaussian + وزن لوني (يحفظ الحواف)
  vec3 sum = c.rgb; float wsum = 1.0;
  for (int i = -1; i <= 1; i++) {
    for (int j = -1; j <= 1; j++) {
      if (i == 0 && j == 0) continue;
      vec2 o = vec2(float(i), float(j)) * px * 2.0;
      vec3 n = S(uv + o).rgb;
      float spatial = exp(-float(i*i + j*j) / 2.0);
      float range   = exp(-dot(n - c.rgb, n - c.rgb) / 0.02);
      float w = spatial * range;
      sum += n * w; wsum += w;
    }
  }
  vec3 smoothed = sum / wsum;
  vec3 col = mix(c.rgb, smoothed, skin);

  // تفتيح منحنى (يحمي الظلال) + تشبع خفيف
  col = mix(col, col * 1.12 + vec3(0.045), uWhiten);
  float lum = dot(col, vec3(0.299,0.587,0.114));
  col = mix(vec3(lum), col, 1.06);

  // Unsharp Mask موجه للمناطق غير الجلدية (عيون/شفاه/شعر)
  vec3 blur3 = (S(uv+vec2(px,0)).rgb + S(uv-vec2(px,0)).rgb +
                S(uv+vec2(0.,px)).rgb + S(uv-vec2(0.,px)).rgb) * 0.25;
  col += (c.rgb - blur3) * uSharpen * (1.0 - skin);

  return vec4(mix(c.rgb, col, uIntensity), c.a);
}
