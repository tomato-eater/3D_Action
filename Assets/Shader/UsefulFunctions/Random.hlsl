#ifndef RANDOM_HLSL_INCLUDED
#define RANDOM_HLSL_INCLUDED

//ランダム関数
float RandomZeroToOne(float3 p)
{
    p = frac(p * float3(443.897, 441.423, 437.195));
    p += dot(p, p.yzx + 13.13);
    return frac((p.x + p.y) * p.z);
}

#endif