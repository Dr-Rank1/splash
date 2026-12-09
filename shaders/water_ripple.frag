#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform vec2 uOrigin;
uniform float uRadius;
uniform float uProgress;
uniform vec4 uColor;

out vec4 fragColor;

void main() {
  vec2 frag = FlutterFragCoord().xy;
  float d = distance(frag, uOrigin);
  float r1 = uRadius * uProgress;
  float r2 = max(0.0, uRadius * (uProgress - 0.16));
  float r3 = max(0.0, uRadius * (uProgress - 0.32));

  float ring1 = smoothstep(8.0, 0.0, abs(d - r1)) * (1.0 - uProgress);
  float ring2 = smoothstep(5.0, 0.0, abs(d - r2)) * (1.0 - uProgress) * 0.55;
  float ring3 = smoothstep(4.0, 0.0, abs(d - r3)) * (1.0 - uProgress) * 0.28;
  // Soft foam disk inside the primary ring.
  float foam = smoothstep(r1 * 0.55, r1 * 0.15, d) * (1.0 - uProgress) * 0.22;
  float a = clamp(ring1 + ring2 + ring3 + foam, 0.0, 1.0) * uColor.a;

  vec3 c = mix(uColor.rgb, vec3(1.0), 0.35 * ring1 + foam);
  fragColor = vec4(c * a, a);
}
