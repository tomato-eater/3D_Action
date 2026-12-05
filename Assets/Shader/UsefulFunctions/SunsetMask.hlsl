#ifndef SUNSETMASK_HLSL_INCLUDED
#define SUNSETMASK_HLSL_INCLUDED

//夕焼け色の強さの割合を渡す
float SunsetMask(float sunHeight, float sunDot)
{
    float sunsetHeightMask = saturate(1.0 - abs(sunHeight * 8.5));  //太陽が水平線近くか判定　高すぎor低すぎの場合 負に
    float sunDirMask = smoothstep(0.25, 1.0, sunDot);               //太陽側なら 1
    
    return sunsetHeightMask * sunDirMask;
}

#endif