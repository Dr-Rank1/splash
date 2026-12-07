#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform vec4 uWorldRect;
uniform float uTime;
uniform float uCount;
uniform float uThickness;
uniform vec4 uEdgeColor;
uniform vec4 uCoreColor;
uniform vec4 uSegs[28];

out vec4 fragColor;

float sdSegment(vec2 p, vec2 a, vec2 b) {
  vec2 pa = p - a;
  vec2 ba = b - a;
  float h = clamp(dot(pa, ba) / max(dot(ba, ba), 0.0001), 0.0, 1.0);
  return length(pa - ba * h);
}

void main() {
  vec2 frag = FlutterFragCoord().xy;
  vec2 worldP = vec2(
    (frag.x - uWorldRect.x) / max(uWorldRect.z, 1.0) * 1000.0,
    (frag.y - uWorldRect.y) / max(uWorldRect.w, 1.0) * 560.0
  );

  float field = 0.0;
  float r = max(uThickness, 3.5);
  for (int i = 0; i < 28; i++) {
    if (float(i) >= uCount) break;
    vec4 s = uSegs[i];
    float d = sdSegment(worldP, s.xy, s.zw);
    float nd = d / r;
    field += exp(-nd * nd * 2.15);
  }

  if (field < 0.22) {
    fragColor = vec4(0.0);
    return;
  }

  float bodyMask = smoothstep(0.52, 0.84, field);
  float glowMask = smoothstep(0.22, 0.70, field) * 0.25;
  float coreMask = smoothstep(0.90, 1.55, field);

  float caustic = 0.5 + 0.5 * sin(worldP.x * 0.085 - uTime * 19.0 + worldP.y * 0.045);
  float specular = smoothstep(1.30, 2.25, field) * (0.42 + 0.36 * caustic);

  vec3 color = mix(uEdgeColor.rgb, uCoreColor.rgb, coreMask);
  color = mix(color, vec3(1.0, 0.99, 0.94), clamp(specular, 0.0, 0.82));

  float alpha = clamp(bodyMask + glowMask * (1.0 - bodyMask), 0.0, 0.95);
  fragColor = vec4(color * alpha, alpha);
}
