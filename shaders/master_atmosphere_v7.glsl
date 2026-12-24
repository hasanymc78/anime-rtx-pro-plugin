//!HOOK MAIN
//!BIND HOOKED
//!DESC Studio Master Anime Atmosphere v7 (Low-Load MAIN Hook + ACES Filmic + OLED Depth)

vec3 toLinear(vec3 c) { return pow(max(c, vec3(0.0)), vec3(2.2)); }
vec3 toGamma(vec3 c) { return pow(max(c, vec3(0.0)), vec3(1.0 / 2.2)); }

vec3 acesFilmic(vec3 x) {
    return clamp((x * (2.51 * x + 0.03)) / (x * (2.43 * x + 0.59) + 0.14), 0.0, 1.0);
}

vec4 hook() {
    vec2 uv = HOOKED_pos;
    vec2 px = HOOKED_pt;
    vec4 color = HOOKED_texOff(0);
    vec3 col = toLinear(color.rgb);

    // 8-Noktalı Çift Yarıçaplı Sinema Bloom (MAIN çözünürlüğünde çalıştığı için GPU yükü çok düşüktür)
    vec3 ring1 = (
        HOOKED_tex(uv + vec2(-1.4, -1.4) * px).rgb +
        HOOKED_tex(uv + vec2( 1.4, -1.4) * px).rgb +
        HOOKED_tex(uv + vec2(-1.4,  1.4) * px).rgb +
        HOOKED_tex(uv + vec2( 1.4,  1.4) * px).rgb
    ) * 0.25;

    vec3 ring2 = (
        HOOKED_tex(uv + vec2(-3.5,  0.0) * px).rgb +
        HOOKED_tex(uv + vec2( 3.5,  0.0) * px).rgb +
        HOOKED_tex(uv + vec2( 0.0, -3.5) * px).rgb +
        HOOKED_tex(uv + vec2( 0.0,  3.5) * px).rgb
    ) * 0.25;

    vec3 bloomLin = toLinear(mix(ring1, ring2, 0.55));
    float bLum = dot(bloomLin, vec3(0.2126, 0.7152, 0.0722));
    col += bloomLin * vec3(1.045, 0.995, 0.935) * smoothstep(0.36, 0.92, bLum) * 0.28;

    // 3B Mikro-Derinlik (Clarity)
    col += (col - toLinear(ring1)) * 0.20;

    // Sinematik Renk Ayrımı + ACES Filmic
    float luma = dot(col, vec3(0.2126, 0.7152, 0.0722));
    col *= mix(vec3(0.955, 0.985, 1.032), vec3(1.038, 1.010, 0.955), smoothstep(0.05, 0.72, luma));
    col = mix(col, acesFilmic(col * 1.06), 0.24);
    col = toGamma(clamp(col, 0.0, 1.25));

    // Cilt Tonu Korumalı Zengin Renk Hacmi
    float maxC = max(col.r, max(col.g, col.b));
    float minC = min(col.r, min(col.g, col.b));
    float sat = maxC - minC;
    float skinProtect = 1.0 - smoothstep(0.02, 0.24, abs(col.r - col.g * 1.15)) * 0.72;
    float sLum = dot(col, vec3(0.299, 0.587, 0.114));
    col = mix(vec3(sLum), col, 1.0 + (0.24 * (1.0 - sat) * skinProtect));

    // İnce Sinematik Odak Vinyeti
    vec2 d = uv - 0.5;
    col *= clamp(1.0 - dot(d, d) * 0.15, 0.87, 1.0);

    return vec4(clamp(col, 0.0, 1.0), color.a);
}
