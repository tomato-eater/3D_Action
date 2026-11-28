#ifndef WAVE_HLSL_INCLUDED
#define WAVE_HLSL_INCLUDED

//不規則な波の関数
float IrregularWave(float2 posXZ, float time)
{
    float wave = 0;
    wave += sin(posXZ.x * 1.3 + posXZ.y * 0.5 + time * 1.2) * 0.5;
    wave += sin(posXZ.x * -0.7 + posXZ.y * 1.3 + time * 1.5) * 0.25;
    wave += cos(posXZ.x * 1.7 + posXZ.y * 1.7 + time * 1.7) * 0.125;
    return wave;
}

#endif