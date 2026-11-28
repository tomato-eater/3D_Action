#ifndef MILKYWAY_HLSL_INCLUDED
#define MILKYWAY_HLSL_INCLUDED

#define REDSTAR float4(5.0, 0.75, 0.45, 1.0)     //赤い星の定義
#define BLUESTAR float4(0.65, 0.82, 5.0, 1.0)    //青い星の定義
#define WHITESTAR float4(1.0, 0.98, 0.95, 1.0)   //白い星の定義

#include "../UsefulFunctions/FBM.hlsl"

//本体の色のグラデーション
half3 MilkyWay(float3 band, float3 rot, float width, float intensity, float3 baseColor, float3 inColor, float3 outColor)
{
    float bandDist = abs(dot(rot, normalize(band))); //帯の中心線からの距離　0 : 中心　1 : 真横
    float bandMask = 1 - smoothstep(0.0, max(0.001, pow(width, 1.5)), bandDist); //指定した幅に収まるようにマスク
    
    float cloudNoise = smoothstep(0.25, 0.95, FBM(rot * 10.0)); //星雲の濃淡をつける

    float density = bandMask * pow(cloudNoise, 2.5) * max(0.01, intensity); //ムラと明るさの強弱をつける

    float3 streakCoord = rot * float3(3.0, 6.0, 3.0);
    float tint = smoothstep(0.175, 0.75, FBM(streakCoord));    //色の比率
    //色をつける
    half3 color = lerp(inColor, baseColor, smoothstep(0.0, 0.3, tint));
    color = lerp(color, outColor, smoothstep(0.5, 1.0, tint));              
    
    return color * density;
}

//周辺の星を描画
float MilkyWayStar(float3 band, float3 rot, float width, float density, float starSize, float brigftness)
{
    float bandDist = abs(dot(rot, normalize(band))); //帯の中心線からの距離　0 : 中心　1 : 真横
    float bandMask = 1 - smoothstep(0.0, max(0.001, width) * 1.1, bandDist); //指定した幅に収まるようにマスク
    bandMask = pow(bandMask, 0.95); //中央ほど密集させる
    
    if (bandMask <= 0.1)   //範囲外なら飛ばす
        return 0.0;
    
    float3 starGrid = floor(rot * density); //空の方向ベクトル(density倍)を升目に区切る
    float starRand = RandomZeroToOne(starGrid + float3(17.3, 41.9, 83.1)); //升目に値を割り振る(ほかの星と少しずらして被らないように)
    
    float threshold = lerp(0.995, 0.9, bandMask);  //中心ほど多めに描画
    
    float3 star = float3(0.0, 0.0, 0.0);
    if (starRand > threshold)
    {
        float3 gridCenter = normalize(starGrid + 0.25);      //星の中心を求める
        float dist = length(rot - gridCenter) * starSize;   //星の形を整える
        float starBrigftness = saturate(1.0 - dist) * brigftness;
                
         //着色
        float colorRand = frac(starRand * 234.56);
        float3 starTint = lerp(BLUESTAR.rgb, WHITESTAR.rgb, smoothstep(0.1, 0.4, colorRand));
        starTint = lerp(starTint, REDSTAR.rgb, smoothstep(0.5, 0.9, colorRand));
                
        bandMask *= smoothstep(0.35, 0.99, FBM(rot * 10.0));
        star = saturate(1.0 - dist) * starTint * starBrigftness * frac(starRand) * pow(bandMask, 1.25); //星の明るさにもムラをつける
    }
    
    return star;
}

#endif
