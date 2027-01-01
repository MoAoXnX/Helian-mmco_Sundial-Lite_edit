#ifdef THE_END
vec3 endSunDirection() {
    return normalize(vec3(END_SUN_DIRECTION_X, END_SUN_DIRECTION_Y, END_SUN_DIRECTION_Z));
}

vec3 endSunColor() {
    return vec3(END_SUN_COLOR_R, END_SUN_COLOR_G, END_SUN_COLOR_B);
}

vec3 endPlanetVirtualPosition() {
    return vec3(0.0, END_PLANET_CAMERA_HEIGHT - cameraPosition.y, 0.0);
}

vec3 endPlanetVirtualDirection(vec3 direction) {
    return vec3(direction.x, -direction.y, direction.z);
}

float endPlanetStarVisibility(vec3 rayDir) {
    vec3 originPos = endPlanetVirtualPosition();
    originPos.y += max(cameraPosition.y + WORLD_BASIC_HEIGHT + earthRadius, 300.0 + earthRadius);
    vec3 virtualDir = endPlanetVirtualDirection(rayDir);
    float radius = length(originPos);
    float b = dot(originPos, virtualDir);
    if (b >= 0.0) {
        return 1.0;
    }
    float impact = sqrt(max(radius * radius - b * b, 0.0));
    return smoothstep(earthRadius, earthRadius + 200.0, impact);
}

vec3 endSkyFlow(vec3 rayDir) {
    float elevation = rayDir.y;
    float heightFade = mix(0.2, 1.0, smoothstep(-1.0, 1.0, elevation));
    const float TAU = 6.28318530718;
    const float FLOW_LOOP_SECONDS = 3600.0;

    float flowHour = fract(frameTimeCounter / FLOW_LOOP_SECONDS);
    float loopWave = END_FLOW_SPEED * FLOW_LOOP_SECONDS * 12.0;
    float warpRateA = floor(loopWave * 0.40 + 0.5);
    float warpRateB = floor(loopWave * 0.65 + 0.5);
    float sheetRateA = floor(loopWave * 0.62 + 0.5);
    float sheetRateB = floor(loopWave * 0.93 + 0.5);
    float sheetRateC = floor(loopWave * 1.60 + 0.5);

    float azimuth = atan(rayDir.x, rayDir.z + 1e-6) / TAU;
    float spatialWave = elevation * END_FLOW_VERTICAL_SCALE * 12.0;

    float baseWarp = azimuth
        + 0.035 * sin(TAU * (2.0 * azimuth + 0.40 * spatialWave) + TAU * warpRateA * flowHour + 0.3)
        + 0.020 * sin(TAU * (3.0 * azimuth + 0.65 * spatialWave) + TAU * warpRateB * flowHour + 1.1);

    float cloudRateA = floor(END_FLOW_SPEED * FLOW_LOOP_SECONDS * 0.38 + 0.5);
    float cloudRateB = floor(END_FLOW_SPEED * FLOW_LOOP_SECONDS * 0.38 * 0.76 + 0.5);
    float cloudCoord = elevation * END_FLOW_VERTICAL_SCALE * 0.38;
    float cloudA = baseCloudNoise(vec2(baseWarp + 0.23, cloudCoord + cloudRateA * flowHour + 0.17));
    float cloudB = baseCloudNoise(vec2(baseWarp * 2.0 + 0.61, cloudCoord * 0.76 + cloudRateB * flowHour + 0.53));
    float warp = baseWarp
        + (cloudA - 0.157) * 0.036
        + (cloudB - 0.157) * 0.015;

    float sheetA = 0.5 + 0.5 * sin(TAU * (2.0 * warp + 0.62 * spatialWave) + TAU * sheetRateA * flowHour + 0.5);
    float sheetB = 0.5 + 0.5 * sin(TAU * (4.0 * warp + 0.93 * spatialWave) + TAU * sheetRateB * flowHour + 1.7);
    float sheetC = 0.5 + 0.5 * sin(TAU * (7.0 * warp + 1.60 * spatialWave) + TAU * sheetRateC * flowHour + 2.9);
    float veilRaw = 0.55 * sheetA + 0.30 * sheetB + 0.15 * sheetC;
    float veil = smoothstep(0.26, 0.80, veilRaw);
    float glow = veilRaw * veilRaw;
    float cloudPattern = smoothstep(0.08, 0.55, cloudA * 0.72 + cloudB * 0.28);

    float ribbon = veil * (0.68 + 0.32 * glow) * (1.0 + (cloudPattern - 0.13) * 0.2);
    float colorBlend = smoothstep(0.04, 0.82, ribbon);
    vec3 flowColor = mix(
        vec3(END_FLOW_COLOR_A_R, END_FLOW_COLOR_A_G, END_FLOW_COLOR_A_B),
        vec3(END_FLOW_COLOR_B_R, END_FLOW_COLOR_B_G, END_FLOW_COLOR_B_B),
        colorBlend
    );
    return flowColor * (ribbon * 0.06 * heightFade);
}

vec3 endPlanetSkyRadiance(vec3 rayDir, out vec3 atmosphere, out vec3 starTransmittance) {
    vec3 virtualPos = endPlanetVirtualPosition();
    vec3 virtualDir = endPlanetVirtualDirection(rayDir);
    vec3 virtualSunDir = endPlanetVirtualDirection(endSunDirection());
    vec4 intersectionData = planetIntersectionData(virtualPos, virtualDir);
    atmosphere = vec3(0.0);
    starTransmittance = vec3(endPlanetStarVisibility(rayDir));
    vec3 sky = singleAtmosphereScattering(
        vec3(0.0), virtualPos, virtualDir, virtualSunDir, intersectionData, vec3(0.0),
        END_PLANET_SKY_LIGHT_STRENGTH, atmosphere
    );
    sky += endFogScattering(114514.0);
    sky += endSkyFlow(rayDir) * starTransmittance;
    return sky;
}

vec3 endSunDisc(vec3 rayDir, float brightness) {
    return renderSun(rayDir, endSunDirection(), endSunColor() * brightness);
}

float endSunHalo(vec3 rayDir) {
    float cosAngle = clamp(dot(rayDir, endSunDirection()), 0.0, 1.0);
    return pow(cosAngle, 91.0);
}
#endif
