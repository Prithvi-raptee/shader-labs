// This is your new shader with the SkSL compatibility fix applied.
#version 300 es
precision mediump float;

// All uniforms for the new shader
uniform float u_time;
uniform vec2 u_resolution;
uniform float u_pixelRatio;
uniform vec2 u_canvasSize;
uniform vec2 u_objectSize;
uniform vec2 u_patternSize;
uniform vec2 u_objectOffset;
uniform vec2 u_patternOffset;
uniform vec4 u_colorBack;
uniform vec4 u_colorFront;
uniform float u_shape;
uniform float u_type;
uniform float u_pxSize;

out vec4 fragColor;

#define TWO_PI 6.283185307179586

// Simplex noise and hash functions (unchanged)
vec3 mod289(vec3 x) { return x - floor(x * (1.0 / 289.0)) * 289.0; }
vec2 mod289(vec2 x) { return x - floor(x * (1.0 / 289.0)) * 289.0; }
vec3 permute(vec3 x) { return mod289(((x*34.0)+1.0)*x); }
float snoise(vec2 v) {
    const vec4 C = vec4(0.211324865405187, 0.366025403784439, -0.577350269189626, 0.024390243902439);
    vec2 i  = floor(v + dot(v, C.yy) );
    vec2 x0 = v -   i + dot(i, C.xx);
    vec2 i1 = (x0.x > x0.y) ? vec2(1.0, 0.0) : vec2(0.0, 1.0);
    vec4 x12 = x0.xyxy + C.xxzz;
    x12.xy -= i1;
    i = mod289(i);
    vec3 p = permute( permute( i.y + vec3(0.0, i1.y, 1.0 )) + i.x + vec3(0.0, i1.x, 1.0 ));
    vec3 m = max(0.5 - vec3(dot(x0,x0), dot(x12.xy,x12.xy), dot(x12.zw,x12.zw)), 0.0);
    m = m*m; m = m*m;
    vec3 x = 2.0 * fract(p * C.www) - 1.0;
    vec3 h = abs(x) - 0.5;
    vec3 ox = floor(x + 0.5);
    vec3 a0 = x - ox;
    m *= 1.79284291400159 - 0.85373472095314 * ( a0*a0 + h*h );
    vec3 g;
    g.x  = a0.x  * x0.x  + h.x  * x0.y;
    g.yz = a0.yz * x12.xz + h.yz * x12.yw;
    return 130.0 * dot(m, g);
}
float hash11(float p) { p = fract(p * 0.1031); p *= p + 33.33; p *= p + p; return fract(p); }
float hash21(vec2 p) { vec3 p3 = fract(vec3(p.xyx) * 0.1031); p3 += dot(p3, p3.yzx + 33.33); return fract((p3.x + p3.y) * p3.z); }
float getSimplexNoise(vec2 uv, float t) { float noise = 0.5 * snoise(uv - vec2(0.0, 0.3 * t)); noise += 0.5 * snoise(2.0 * uv + vec2(0.0, 0.32 * t)); return noise; }

// Corrected Bayer Matrix lookup using logic
float getBayerValue(vec2 uv, int size) {
    ivec2 pos = ivec2(mod(uv, float(size)));
    int index = pos.y * size + pos.x;
    float val = 0.0;
    if (size == 2) {
        if (index == 0) val = 0.0; if (index == 1) val = 2.0;
        if (index == 2) val = 3.0; if (index == 3) val = 1.0;
        return val / 4.0;
    }
    if (size == 4) {
        if (index == 0) val = 0.0; if (index == 1) val = 8.0; if (index == 2) val = 2.0; if (index == 3) val = 10.0;
        if (index == 4) val = 12.0; if (index == 5) val = 4.0; if (index == 6) val = 14.0; if (index == 7) val = 6.0;
        if (index == 8) val = 3.0; if (index == 9) val = 11.0; if (index == 10) val = 1.0; if (index == 11) val = 9.0;
        if (index == 12) val = 15.0; if (index == 13) val = 7.0; if (index == 14) val = 13.0; if (index == 15) val = 5.0;
        return val / 16.0;
    }
    if (size == 8) {
        if (index == 0) val = 0.0; if (index == 1) val = 32.0; if (index == 2) val = 8.0; if (index == 3) val = 40.0; if (index == 4) val = 2.0; if (index == 5) val = 34.0; if (index == 6) val = 10.0; if (index == 7) val = 42.0;
        if (index == 8) val = 48.0; if (index == 9) val = 16.0; if (index == 10) val = 56.0; if (index == 11) val = 24.0; if (index == 12) val = 50.0; if (index == 13) val = 18.0; if (index == 14) val = 58.0; if (index == 15) val = 26.0;
        if (index == 16) val = 12.0; if (index == 17) val = 44.0; if (index == 18) val = 4.0; if (index == 19) val = 36.0; if (index == 20) val = 14.0; if (index == 21) val = 46.0; if (index == 22) val = 6.0; if (index == 23) val = 38.0;
        if (index == 24) val = 60.0; if (index == 25) val = 28.0; if (index == 26) val = 52.0; if (index == 27) val = 20.0; if (index == 28) val = 62.0; if (index == 29) val = 30.0; if (index == 30) val = 54.0; if (index == 31) val = 22.0;
        if (index == 32) val = 3.0; if (index == 33) val = 35.0; if (index == 34) val = 11.0; if (index == 35) val = 43.0; if (index == 36) val = 1.0; if (index == 37) val = 33.0; if (index == 38) val = 9.0; if (index == 39) val = 41.0;
        if (index == 40) val = 51.0; if (index == 41) val = 19.0; if (index == 42) val = 59.0; if (index == 43) val = 27.0; if (index == 44) val = 49.0; if (index == 45) val = 17.0; if (index == 46) val = 57.0; if (index == 47) val = 25.0;
        if (index == 48) val = 15.0; if (index == 49) val = 47.0; if (index == 50) val = 7.0; if (index == 51) val = 39.0; if (index == 52) val = 13.0; if (index == 53) val = 45.0; if (index == 54) val = 5.0; if (index == 55) val = 37.0;
        if (index == 56) val = 63.0; if (index == 57) val = 31.0; if (index == 58) val = 55.0; if (index == 59) val = 23.0; if (index == 60) val = 61.0; if (index == 61) val = 29.0; if (index == 62) val = 53.0; if (index == 63) val = 21.0;
        return val / 64.0;
    }
    return 0.0;
}

void main() {
    float t = 0.5 * u_time;

    // Sizing calculations using the new uniforms
    vec2 uv = gl_FragCoord.xy / u_resolution;
    vec2 pxSizeUv = floor(uv * u_resolution / u_pxSize);
    vec2 patternUV = (uv * u_canvasSize - u_patternOffset) / u_patternSize;
    vec2 objectUV = (uv * u_canvasSize - u_objectOffset) / u_objectSize;

    vec2 dithering_uv = pxSizeUv;
    vec2 ditheringNoise_uv = uv * u_resolution;
    vec2 shape_uv = objectUV;
    if (u_shape < 3.5) {
        shape_uv = patternUV;
    }

    // Shape and Dithering logic (unchanged)
    float shape = 0.0;
    if (u_shape < 1.5) {
        shape_uv *= 0.001;
        shape = 0.5 + 0.5 * getSimplexNoise(shape_uv, t);
        shape = smoothstep(0.3, 0.9, shape);
    } else if (u_shape < 2.5) {
        shape_uv *= 0.003;
        for (float i = 1.0; i < 6.0; i++) {
            shape_uv.x += 0.6 / i * cos(i * 2.5 * shape_uv.y + t);
            shape_uv.y += 0.6 / i * cos(i * 1.5 * shape_uv.x + t);
        }
        shape = 0.15 / abs(sin(t - shape_uv.y - shape_uv.x));
        shape = smoothstep(0.02, 1.0, shape);
    } else if (u_shape < 3.5) {
        shape_uv *= 0.05;
        float stripeIdx = floor(2.0 * shape_uv.x / TWO_PI);
        float rand = hash11(stripeIdx * 10.0);
        rand = sign(rand - 0.5) * pow(0.1 + abs(rand), 0.4);
        shape = sin(shape_uv.x) * cos(shape_uv.y - 5.0 * rand * t);
        shape = pow(abs(shape), 6.0);
    } else if (u_shape < 4.5) {
        shape_uv *= 4.0;
        float wave = cos(0.5 * shape_uv.x - 2.0 * t) * sin(1.5 * shape_uv.x + t) * (0.75 + 0.25 * cos(3.0 * t));
        shape = 1.0 - smoothstep(-1.0, 1.0, shape_uv.y + wave);
    } else if (u_shape < 5.5) {
        float dist = length(shape_uv);
        float waves = sin(pow(dist, 1.7) * 7.0 - 3.0 * t) * 0.5 + 0.5;
        shape = waves;
    } else if (u_shape < 6.5) {
        float l = length(shape_uv);
        float angle = 6.0 * atan(shape_uv.y, shape_uv.x) + 4.0 * t;
        float twist = 1.2;
        float offset = pow(l, -twist) + angle / TWO_PI;
        float mid = smoothstep(0.0, 1.0, pow(l, twist));
        shape = mix(0.0, fract(offset), mid);
    } else {
        shape_uv *= 2.0;
        float d = 1.0 - pow(length(shape_uv), 2.0);
        vec3 pos = vec3(shape_uv, sqrt(d));
        vec3 lightPos = normalize(vec3(cos(1.5 * t), 0.8, sin(1.25 * t)));
        shape = 0.5 + 0.5 * dot(lightPos, pos);
        shape *= step(0.0, d);
    }
    int type = int(floor(u_type));
    float dithering = 0.0;
    switch (type) {
        case 1: { dithering = step(hash21(ditheringNoise_uv), shape); } break;
        case 2: dithering = getBayerValue(dithering_uv, 2); break;
        case 3: dithering = getBayerValue(dithering_uv, 4); break;
        default: dithering = getBayerValue(dithering_uv, 8); break;
    }
    dithering -= 0.5;
    float res = step(0.5, shape + dithering);
    vec3 finalColor = mix(u_colorBack.rgb, u_colorFront.rgb, res);
    float finalAlpha = mix(u_colorBack.a, u_colorFront.a, res);
    fragColor = vec4(finalColor, finalAlpha);
}