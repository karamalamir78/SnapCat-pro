// نفس خوارزمية shaders/beauty.frag — نسخة MSL
#include <metal_stdlib>
using namespace metal;

vertex float4 passthroughVert(uint vid [[vertex_id]]) {
    float2 p[] = {{-1,-1},{1,-1},{-1,1},{1,1}};
    return float4(p[vid], 0, 1);
}

constant float smoothAmt [[function_constant(0)]];
constant float whitenAmt [[function_constant(1)]];
constant float sharpenAmt [[function_constant(2)]];
constant float intensityAmt [[function_constant(3)]];

static float isSkin(float3 rgb) {
    float y = dot(rgb, float3(0.299,0.587,0.114));
    float cb = 0.5 - 0.168736*rgb.r - 0.331264*rgb.g + 0.5*rgb.b;
    float cr = 0.5 + 0.5*rgb.r - 0.418688*rgb.g - 0.081312*rgb.b;
    return step(0.33,cb)*step(cb,0.48)*step(0.42,cr)*step(cr,0.60)*smoothstep(0.25,0.75,y);
}

fragment float4 beautyFrag(float4 pos [[position]],
    texture2d<float> tex [[texture(0)]],
    sampler s [[sampler(0)]],
    constant float2 &res [[buffer(0)]]) {
    float2 uv = pos.xy / res;
    float4 c = tex.sample(s, uv);
    float px = 1.0 / res.x;
    float skin = isSkin(c.rgb) * smoothAmt;
    float3 sum = c.rgb; float wsum = 1.0;
    for (int i=-1;i<=1;i++) for (int j=-1;j<=1;j++) {
        if (i==0&&j==0) continue;
        float3 n = tex.sample(s, uv + float2(i,j)*px*2.0).rgb;
        float w = exp(-float(i*i+j*j)/2.0) * exp(-dot(n-c.rgb,n-c.rgb)/0.02);
        sum += n*w; wsum += w;
    }
    float3 col = mix(c.rgb, sum/wsum, skin);
    col = mix(col, col*1.12 + float3(0.045), whitenAmt);
    float lum = dot(col, float3(0.299,0.587,0.114));
    col = mix(float3(lum), col, 1.06);
    float3 b4 = (tex.sample(s,uv+float2(px,0)).rgb + tex.sample(s,uv-float2(px,0)).rgb +
                 tex.sample(s,uv+float2(0,px)).rgb + tex.sample(s,uv-float2(0,px)).rgb)*0.25;
    col += (c.rgb - b4) * sharpenAmt * (1.0 - skin);
    return float4(mix(c.rgb, col, intensityAmt), c.a);
}
