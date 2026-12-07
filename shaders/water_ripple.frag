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

  float ring1 = smoothstep(8.0, 0.0, abs(d - r1)) * (1.0 - uProgress);
  float ring2 = smoothstep(5.0, 0.0, abs(d - r2)) * (1.0 - uProgress) * 0.55;
  float a = clamp(ring1 + ring2, 0.0, 1.0) * uColor.a;

  vec3 c = mix(uColor.rgb, vec3(1.0), 0.35 * ring1);
  fragColor = vec4(c * a, a);
}
