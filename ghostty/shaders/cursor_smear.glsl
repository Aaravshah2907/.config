// Smooth theme-aware cursor smear shader for Ghostty 1.4+
// Uses iCurrentCursorColor so it adapts automatically to theme-switch palettes.

float sdBox(in vec2 p, in vec2 xy, in vec2 b) {
    vec2 d = abs(p - xy) - b;
    return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0);
}

vec2 normalizeCoord(vec2 value, float isPosition) {
    return (value * 2.0 - (iResolution.xy * isPosition)) / iResolution.y;
}

float getSdfRectangle(in vec2 p, in vec2 xy, in vec2 b) {
    return sdBox(p, xy, b);
}

float seg(in vec2 p, in vec2 a, in vec2 b, inout float s, float d) {
    vec2 e = b - a;
    vec2 w = p - a;
    vec2 proj = a + e * clamp(dot(w, e) / dot(e, e), 0.0, 1.0);
    float segd = dot(p - proj, p - proj);
    d = min(d, segd);

    float c0 = step(0.0, p.y - a.y);
    float c1 = 1.0 - step(0.0, p.y - b.y);
    float c2 = 1.0 - step(0.0, e.x * w.y - e.y * w.x);
    float allCond = c0 * c1 * c2;
    float noneCond = (1.0 - c0) * (1.0 - c1) * (1.0 - c2);
    float flip = mix(1.0, -1.0, step(0.5, allCond + noneCond));
    s *= flip;
    return d;
}

float getSdfParallelogram(in vec2 p, in vec2 v0, in vec2 v1, in vec2 v2, in vec2 v3) {
    float s = 1.0;
    float d = dot(p - v0, p - v0);
    d = seg(p, v0, v3, s, d);
    d = seg(p, v1, v0, s, d);
    d = seg(p, v2, v1, s, d);
    d = seg(p, v3, v2, s, d);
    return s * sqrt(d);
}

float ease(float x) {
    return pow(1.0 - x, 3.0);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    fragColor = texture(iChannel0, fragCoord.xy / iResolution.xy);
    if (iFocus == 0) return;

    const float DURATION = 0.16;
    float progress = clamp((iTime - iTimeCursorChange) / DURATION, 0.0, 1.0);
    if (progress >= 1.0) return;

    vec2 vu = normalizeCoord(fragCoord, 1.0);
    vec2 offsetFactor = vec2(-0.5, 0.5);

    vec4 currentCursor = vec4(
        normalizeCoord(iCurrentCursor.xy, 1.0),
        normalizeCoord(iCurrentCursor.zw, 0.0)
    );
    vec4 previousCursor = vec4(
        normalizeCoord(iPreviousCursor.xy, 1.0),
        normalizeCoord(iPreviousCursor.zw, 0.0)
    );

    vec2 centerCC = currentCursor.xy - (currentCursor.zw * offsetFactor);
    vec2 centerCP = previousCursor.xy - (previousCursor.zw * offsetFactor);

    // Skip smear on tiny single-cell steps if desired, or keep smooth for all jumps
    float dist = distance(centerCC, centerCP);
    if (dist < 0.001) return;

    float eased = ease(progress);
    vec2 trailCenter = mix(centerCP, centerCC, 1.0 - eased);

    vec2 halfSizeCC = currentCursor.zw * 0.5;
    vec2 halfSizeCP = previousCursor.zw * 0.5;

    float sdfCurrent = getSdfRectangle(vu, centerCC, halfSizeCC);
    float sdfTrail = getSdfParallelogram(
        vu,
        centerCC + vec2(-halfSizeCC.x, halfSizeCC.y),
        centerCC + vec2(halfSizeCC.x, -halfSizeCC.y),
        trailCenter + vec2(halfSizeCP.x, -halfSizeCP.y),
        trailCenter + vec2(-halfSizeCP.x, halfSizeCP.y)
    );

    float alpha = (1.0 - smoothstep(0.0, 0.006, sdfTrail)) * (1.0 - progress) * 0.65;
    // Do not draw over the current cursor itself so text under cursor stays crisp
    alpha *= smoothstep(-0.002, 0.002, sdfCurrent);

    vec3 trailColor = iCurrentCursorColor.rgb;
    fragColor = mix(fragColor, vec4(trailColor, fragColor.a), clamp(alpha, 0.0, 1.0));
}
