#version 460 core
#include <flutter/runtime_effect.glsl>

// A drawn map with depth: near things slide more than far ones as the view
// moves, the sea ripples and glints, clouds drift over it, and mist lies on
// the places not reached yet. The pictures come from tool/scenes/build_map.py.
// MapCamera.project in the app does the same sum as this for the markers.

precision highp float;

uniform vec2 uSize;    // The view, in logical pixels.
uniform vec2 uCenter;  // The point of the map in its middle, 0..1.
uniform vec2 uExtent;  // The whole map's size, in logical pixels.
uniform vec2 uTilt;    // How far the nearest point slides, in parts of the map.
uniform float uFocus;  // The nearness that stays in place.
uniform float uTime;
uniform vec4 uClearing; // Mist that lifts: middle, radius (of the width), strength.

uniform sampler2D uPicture;
uniform sampler2D uDepth;
uniform sampler2D uNoise;
uniform sampler2D uMist;  // How thick the other mist lies, in red.

out vec4 fragColor;

// Ready-made patterns; working them out here is far too slow for a phone.
// The tile has a border of one pixel, so it repeats without a seam.
vec2 tile(vec2 p) {
  return (fract(p) * 254.0 + 1.0) / 256.0;
}

float noise(vec2 p) {
  return texture(uNoise, tile(p / 32.0)).r;
}

float cloud(vec2 p) {
  return texture(uNoise, tile(p / 8.0)).g;
}

void main() {
  vec2 aspect = vec2(1.0, uExtent.y / uExtent.x);
  vec2 flat_ = uCenter + (FlutterFragCoord().xy - uSize * 0.5) / uExtent;

  // Things slide by a few pixels of the depth picture at most, so two looks
  // settle on what shows here.
  float hit = texture(uDepth, clamp(flat_, 0.0, 1.0)).r;
  vec2 ground = texture(uDepth, clamp(flat_ + uTilt * (hit - uFocus), 0.0, 1.0)).rg;
  hit = ground.r;
  vec2 at = clamp(flat_ + uTilt * (hit - uFocus), 0.0, 1.0);

  float water = ground.g;
  vec2 ripple = vec2(0.0);
  float glint = 0.0;
  if (water > 0.0) {
    // Flat, wide waves; toward the horizon they calm down.
    float near = smoothstep(0.0, 0.5, hit);
    vec2 sea = at * aspect * vec2(38.0, 95.0);
    float wave = noise(sea + vec2(uTime * 0.35, uTime * 0.5));
    float wave2 = noise(sea * vec2(1.7, 1.4) - vec2(uTime * 0.45, uTime * 0.3) + 11.0);
    ripple = vec2(wave - 0.5, wave2 - 0.5) * mix(0.0008, 0.004, near) * water;
    glint = water * smoothstep(0.62, 0.92, wave * 0.5 + wave2 * 0.5) * mix(0.35, 1.0, near);
  }
  vec3 color = texture(uPicture, clamp(at + ripple, 0.0, 1.0)).rgb;
  color += glint * vec3(0.26, 0.24, 0.18);

  // Shadows of clouds passing over the land.
  float shade = smoothstep(0.5, 0.75, cloud(at * aspect * 3.0 + vec2(uTime * 0.03, uTime * 0.012)));
  color *= 1.0 - 0.16 * shade * smoothstep(0.0, 0.2, hit);

  // Mist on the places still to come.
  float mist = texture(uMist, at).r;
  if (uClearing.w > 0.0) {
    float away = length((at - uClearing.xy) * aspect) / uClearing.z;
    mist = max(mist, (1.0 - smoothstep(0.45, 1.0, away)) * uClearing.w);
  }
  if (mist > 0.0) {
    float drift = cloud(at * aspect * 9.0 + vec2(uTime * 0.10, -uTime * 0.04));
    float veil = clamp(mist * (0.62 + 0.75 * (drift - 0.35)), 0.0, 0.92);
    color = mix(color, vec3(0.86, 0.88, 0.90), veil);
  }

  // Thin clouds close to the eye slide the most of all.
  vec2 sky = (flat_ + uTilt * 2.2) * aspect;
  float high = cloud(sky * 2.2 + vec2(uTime * 0.022, uTime * 0.006) + 3.0);
  color = mix(color, vec3(1.0, 0.99, 0.96), smoothstep(0.62, 0.9, high) * 0.45);

  fragColor = vec4(color, 1.0);
}
