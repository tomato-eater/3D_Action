#ifndef STAR_HLSL_INCLUDED
#define STAR_HLSL_INCLUDED

#define REDSTAR float4(5.0, 0.75, 0.45, 1.0)     //赤い星の定義
#define BLUESTAR float4(0.65, 0.82, 5.0, 1.0)    //青い星の定義
#define WHITESTAR float4(1.0, 0.98, 0.95, 1.0)   //白い星の定義

#include "../UsefulFunctions/Random.hlsl"

float3 Star(float3 dir, float density, float size, float brigftness)
{
    float3 grid = floor(dir * density); //空の方向ベクトル(_StarDensity倍)を升目に区切る
    float rand = RandomZeroToOne(grid); //升目に値を割り振る
    
    float3 star = float3(0.0, 0.0, 0.0);
    if (rand > 0.985)
    {
        float3 gridCenter = normalize(grid + 0.5); //星の中心を求める
        float dist = length(dir - gridCenter) * size; //位置 形 を整える
        float starBrigftness = saturate(1.0 - dist) * brigftness;
        
        float colorRand = frac(rand * 567.89);
        
        //色をつける
        float3 starTint = lerp(BLUESTAR.rgb, WHITESTAR.rgb, smoothstep(0.1, 0.35, colorRand));
        starTint = lerp(starTint, REDSTAR.rgb, smoothstep(0.75, 0.9, colorRand));
        
        star = starTint * starBrigftness; //強く光らせる
    }
    return star;
}

#endif