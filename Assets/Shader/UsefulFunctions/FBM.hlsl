#ifndef FBM_HLSL_INCLUDED
#define FBM_HLSL_INCLUDED

#include "Random.hlsl"

float Noise3D(float3 p)
{
    float3 i = floor(p); //値を整数にそろえる
    float3 f = frac(p); //値を小数部分にそろえる
    f = f * f * (3.0 - 2.0 * f); //滑らかなS字カーブに補間
    
    //立方体の8つの頂点のランダム値を滑らかに混ぜる
    float n000 = RandomZeroToOne(i + float3(0, 0, 0));
    float n100 = RandomZeroToOne(i + float3(1, 0, 0));
    float n010 = RandomZeroToOne(i + float3(0, 1, 0));
    float n110 = RandomZeroToOne(i + float3(1, 1, 0));
    float n001 = RandomZeroToOne(i + float3(0, 0, 1));
    float n101 = RandomZeroToOne(i + float3(1, 0, 1));
    float n011 = RandomZeroToOne(i + float3(0, 1, 1));
    float n111 = RandomZeroToOne(i + float3(1, 1, 1));
    
    float nx00 = lerp(n000, n100, f.x);
    float nx10 = lerp(n010, n110, f.x);
    float nx01 = lerp(n001, n101, f.x);
    float nx11 = lerp(n011, n111, f.x);
    
    float nxy0 = lerp(nx00, nx10, f.y);
    float nxy1 = lerp(nx01, nx11, f.y);
    
    return lerp(nxy0, nxy1, f.z);
}

float FBM(float3 p)
{
    float value = 0.0;
    float amplitude = 0.5;
    
    for (int i = 0; i < 8; i++)//模様の重ねる回数
    {
        value += amplitude * Noise3D(p);
        p *= 2.5; //模様を細かくする
        amplitude *= 0.5; //模様サイズを小さくする
    }
    
    return value;
}

#endif