#ifndef WAVE_HLSL_INCLUDED
#define WAVE_HLSL_INCLUDED

//不規則な波の関数
float IrregularWave(float2 posXZ, float time)
{
    float h = 0.0;
                // 異なる方向と周波数で波を重ねる
    h += sin(posXZ.x * 1.0 + posXZ.y * 0.5 + time * 1.1) * 0.5;
    h += sin(posXZ.x * -0.7 + posXZ.y * 1.3 + time * 1.4) * 0.35;
    h += sin(posXZ.x * 2.1 - posXZ.y * 1.8 + time * 0.5) * 0.15;
    h += cos(posXZ.x * 1.7 + posXZ.y * 2.9 - time * 0.75) * 0.08;
    return h;
}

float4 GerstnerWave(float2 posXZ, float2 dir, float steepness, float freq, float speed, float time)
{
    dir = normalize(dir);
    float phase = dot(dir, posXZ) * freq - time * speed;
    float s = sin(phase);
    float c = cos(phase);

                // 横方向(XZ)にも頂点を押し出すことで、波が尖り砂浜を駆け上がる動きになる！
    float pushAmount = (steepness / freq) * c;
    float3 offset;
    offset.x = dir.x * pushAmount;
    offset.z = dir.y * pushAmount;
    offset.y = (steepness / freq) * s;

                // s が 1.0 に近いほど「波の頂上（押し寄せている瞬間）」
    float crest = saturate(s * 0.5 + 0.5);
    return float4(offset, crest);
}

#endif