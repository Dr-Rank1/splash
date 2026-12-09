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
  float along = 0.0;
  float alongW = 0.0;
  float r = max(uThickness, 3.5);
  for (int i = 0; i < 28; i++) {
    if (float(i) >= uCount) break;
    vec4 s = uSegs[i];
    float d = sdSegment(worldP, s.xy, s.zw);
    float nd = d / r;
    float w = exp(-nd * nd * 2.15);
    field += w;
    // Gradient along stream length via segment index.
    along += w * (float(i) / max(uCount, 1.0));
    alongW += w;
  }

  if (field < 0.22) {
    fragColor = vec4(0.0);
    return;
  }

  float bodyMask = smoothstep(0.52, 0.84, field);
  float glowMask = smoothstep(0.22, 0.70, field) * 0.25;
  float coreMask = smoothstep(0.90, 1.55, field);

  float caustic = 0.5 + 0.5 * sin(worldP.x * 0.085 - uTime * 19.0 + worldP.y * 0.045);
  // Refraction-like highlight band offset from core.
  float refract = smoothstep(0.75, 1.35, field) *
      (0.35 + 0.40 * sin(worldP.y * 0.11 - uTime * 14.0 + worldP.x * 0.05));
  float specular = smoothstep(1.30, 2.25, field) * (0.42 + 0.36 * caustic);

  float tAlong = alongW > 0.001 ? clamp(along / alongW, 0.0, 1.0) : 0.0;
  vec3 gradedEdge = mix(uEdgeColor.rgb, uCoreColor.rgb * 0.85, tAlong * 0.55);
  vec3 gradedCore = mix(uCoreColor.rgb, vec3(1.0, 0.98, 0.90), tAlong * 0.35);

  vec3 color = mix(gradedEdge, gradedCore, coreMask);
  color = mix(color, vec3(0.92, 0.97, 1.0), clamp(refract * 0.55, 0.0, 0.55));
  color = mix(color, vec3(1.0, 0.99, 0.94), clamp(specular, 0.0, 0.82));

  // Foam flecks near thicker field peaks (impact-adjacent brightness).
  float foam = smoothstep(1.45, 2.1, field) * (0.25 + 0.25 * caustic);
  color = mix(color, vec3(1.0), clamp(foam, 0.0, 0.4));

  float alpha = clamp(bodyMask + glowMask * (1.0 - bodyMask), 0.0, 0.95);
  fragColor = vec4(color * alpha, alpha);
}
