Shader "Custom/Ocean"
{
    Properties
    {
        [Header(WaterColor)]
        _ShallowColor ("浅瀬の色", Color) = (0.05, 0.55, 0.6, 0.3)
        _DeepColor ("深海の色", Color) = (0.0, 0.21, 0.38, 0.98) 
        _WeavColor ("さざ波の色", Color) = (0.0, 0.3, 0.3, 0.0)
        _UnderwaterColor ("水中の色", Color) = (0.04, 0.35, 0.45, 0.9)
        _DepthDistance ("深海判定の距離", Float) = 20.0

        [Header(ReflectionColor)]
        _DayReflectionColor ("通常の空色", Color) = (0.55, 0.8, 0.95, 1.0)
        _SunsetReflectionColor ("夕焼け色", Color) = (0.95, 0.4, 0.15, 1.0)
        _NightReflectionColor ("夜色", Color) = (0.14, 0.24, 0.34, 1.0)

        [Header(Shore Foam)]
        _FoamColor ("波打ち際の泡の色", Color) = (0.95, 0.98, 1.0, 0.9)
        _FoamDistance ("泡が出る幅", Float) = 1.5

        [Header(Ripples)]
        _RippleScale ("さざ波の密度", Float) = 1.5
        _RippleStrength ("凹凸の強さ", Float) = 0.25
        _FresnelPower ("フレネルの強さ", Float) = 4.0

        [Header(Reflection Sun)]
        _SunReflectionColor ("太陽の反射色", Color) = (1.0, 0.95, 0.85, 1.0)
        _SunTop ("太陽が隠れる箇所への微調整", Float) = 0.065
        _SunGlossiness ("太陽の反射の幅", Float) = 50
        _SunReflectionIntensity ("太陽の反射の明るさ", Range(0.01, 10)) = 2.0

        [Header(Reflection Moon)]
        _MoonReflectionColor ("月の反射色", Color) = (0.7, 0.85, 1.0, 1.0)
        _MoonTop ("月が隠れる箇所への微調整", Float) = 0.06
        _MoonGlossiness ("月の反射の幅", Float) = 50
        _MoonReflectionIntensity ("月の反射の明るさ",  Range(0.01, 10)) = 1.5
    }

    SubShader
    {
        Tags 
        { 
            "RenderType" = "Transparent" 
            "Queue" = "Transparent"
            "RenderPipeline" = "UniversalPipeline" 
        }

        Blend SrcAlpha OneMinusSrcAlpha
        ZWrite Off
        Cull Off

        Pass
        {
            HLSLPROGRAM

            #pragma vertex vert
            #pragma fragment frag

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl" 
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DeclareDepthTexture.hlsl"
            #include "../UsefulFunctions/Wave.hlsl"
            #include "../UsefulFunctions/SunsetMask.hlsl"

            struct Input
            {
                float4 positionOS : POSITION;
            };

            struct Output
            {
                float4 positionCS : SV_POSITION;
                float3 positionWS : TEXCOORD0;
                float4 screenPos : TEXCOORD1;
                float waveCrest : TEXCOORD2;
            };

            CBUFFER_START(UnityPerMaterial)
                float4 _ShallowColor;
                float4 _DeepColor;
                float4 _WeavColor;
                float4 _UnderwaterColor;
                float4 _SkyReflectionColor;
                float4 _DayReflectionColor;
                float4 _SunsetReflectionColor;
                float4 _NightReflectionColor;
                float4 _FoamColor;
                float4 _SunReflectionColor;
                float4 _MoonReflectionColor;

                float2 _WaveDirection;

                float _DepthDistance;        
                float _WaveSpeed;
                float _WaveHeight;
                float _WaveSteepness;
                float _WaveFrequency;
                float _FoamDistance;
                float _RippleScale;
                float _RippleStrength;
                float _FresnelPower;
                float _SunTop;
                float _SunGlossiness;
                float _SunReflectionIntensity;
                float _MoonTop;
                float _MoonGlossiness;
                float _MoonReflectionIntensity;

                float _CloudCoverage;   //C#から値を受け取る　曇り具合
            CBUFFER_END

            Output vert(Input input)
            {
                Output output;

                float3 positionWS = TransformObjectToWorld(input.positionOS.xyz);

                //カメラ距離に応じて波の高さを減らす
                float dist = distance(_WorldSpaceCameraPos, positionWS);
                float distanceFade = saturate(1.0 - dist * 0.005);

                //ゲルストナー波の方向になるもの
                float2 dir1 = length(_WaveDirection) > 0.01 ?  _WaveDirection : float2(1.0, 0.0);
                float2 dir2 = float2(dir1.x * 0.8 - dir1.y * 0.6, dir1.x * 0.6 + dir1.y * 0.8);
                float2 dir3 = float2(dir1.x * 0.9 - dir1.y * 0.4, dir1.x * 0.4 + dir1.y * 0.9);
                //ゲルストナー波
                float4 w1 = GerstnerWave(positionWS.xz, dir1, _WaveSteepness * 0.5, _WaveFrequency      , _WaveSpeed      , _Time.y);
                float4 w2 = GerstnerWave(positionWS.xz, dir2, _WaveSteepness * 0.3, _WaveFrequency * 1.6, _WaveSpeed * 1.6, _Time.y);
                float4 w3 = GerstnerWave(positionWS.xz, dir3, _WaveSteepness * 0.2, _WaveFrequency * 0.7, _WaveSpeed * 0.7, _Time.y);
                //波立たせる
                positionWS += (w1.xyz + w2.xyz + w3.xyz) * (_WaveHeight + pow(_CloudCoverage, 1.75) * 0.1) * distanceFade;

                output.positionWS = positionWS;
                output.positionCS = TransformWorldToHClip(positionWS);
                output.screenPos = ComputeScreenPos(output.positionCS);
                output.waveCrest = w1.w + w2.w;

                return output;
            }

            half4 frag(Output input, bool isFrontFace : SV_IsFrontFace) : SV_Target
            {
                float time = _Time.y * _WaveSpeed;
                float3 viewDir = normalize(_WorldSpaceCameraPos - input.positionWS); // カメラへの視線方向
                float dist = distance(_WorldSpaceCameraPos, input.positionWS);       //カメラとの距離を測る
                
                Light mainLight = GetMainLight();
                float3 sunDir = normalize(mainLight.direction);     //太陽の方向
                float sunHeight = sunDir.y;
                float3 moonDir = -sunDir;                           //月の方向
                float moonHeight = moonDir.y;

                //深度を測る
                float2 screenUV = input.screenPos.xy / input.screenPos.w;   //画面上でのUV座標
                float rawDepth = SampleSceneDepth(screenUV);
                float sceneEyeDepth = LinearEyeDepth(rawDepth, _ZBufferParams); //カメラから地面
                float waterDepth = max(0.0, sceneEyeDepth - input.screenPos.w); // - カメラから水面で深さを測る
                //深度を基準に着色
                float depthRatio = saturate(waterDepth / max(0.01, _DepthDistance));
                half4 waterColor = lerp(_ShallowColor, _DeepColor, pow(depthRatio, 0.15));

                //さざ波
                float2 rippleUV = input.positionWS.xz * _RippleScale;
                float eps = 0.5;   //ずらす距離
                float hCenter = IrregularWave(rippleUV, time * 1.5);
                float hRight = IrregularWave(rippleUV + float2(eps, 0.0), time * 1.5);
                float hUp = IrregularWave(rippleUV + float2(0.0, eps), time * 1.5);
                
                //さざ波の計算
                float3 normalWS = normalize(float3(
                    (hCenter - hRight) * _RippleStrength / eps,
                    1.0,
                    (hCenter - hUp) * _RippleStrength / eps
                ));
                

                float NdotV = saturate(dot(normalWS, viewDir));     //波の法線ベクトルとカメラ向きの差

                //遠くのさざ波は色の影響力を下げる
                float distanceFade = saturate(1.0 - dist * 0.005);
                //さざ波を着色
                waterColor += NdotV * _WeavColor  * distanceFade;
                
               
                //反射
                float cloudAttenuation = 1.0 - smoothstep(0.65, 1.0, _CloudCoverage);

                //フレネル
                float fresnel = pow(1.0 - NdotV, _FresnelPower);    //フレネル強度

                //反射先の空
                float3 reflecDir = reflect(-viewDir, normalWS);         //反射先のベクトル
                float reflSunDot = dot(normalize(reflecDir), sunDir);   //上記のベクトルと太陽の位置との差

                float reflDayFactor = smoothstep(0.0, 0.4, sunHeight + reflSunDot * 0.25);
                half3 currentSkyRefl = lerp(_NightReflectionColor.rgb, _DayReflectionColor.rgb, reflDayFactor);

                float sunsetMask = SunsetMask(sunHeight, reflSunDot);    

                currentSkyRefl = lerp(currentSkyRefl, _SunsetReflectionColor.rgb, sunsetMask * 0.9);
                waterColor.rgb = lerp(waterColor.rgb, currentSkyRefl, fresnel * cloudAttenuation);

                //水中から見た水面
                if(!isFrontFace)
                {
                    waterColor *= 0.8;

                    return waterColor;
                }


                float shoreRatio = saturate(waterDepth / max(0.01, _FoamDistance));
                float foamNoise = IrregularWave(input.positionWS.xz * _WaveSpeed, time); //泡の細かさと動き

                float leadingEdge = smoothstep(input.waveCrest, 0.02, shoreRatio + foamNoise * 0.2);

                float wavePhase = (shoreRatio + input.waveCrest) * 25  + _Time.y * _WaveSpeed;  
                float rawLine = sin(wavePhase) + foamNoise;

                float sharpLines = smoothstep(0.65, 1.0, rawLine) / (1.0 - shoreRatio); //泡のリング
                
                float finalFoam = saturate(leadingEdge + sharpLines);
                finalFoam *= (1.0 - smoothstep(0.65, 1.0, shoreRatio));     //沖では泡を消す

                waterColor.rgb = lerp(waterColor.rgb, _FoamColor.rgb, pow(finalFoam * _FoamColor.a, 0.25));

                //関数化出来そう
                //光の反射
                //太陽の反射
                float3 sunHalf = normalize(sunDir + viewDir + float3(0.0, _SunTop, 0.0));
                float sunNdotH = saturate(dot(normalWS, sunHalf));
                float sunSpec = pow(sunNdotH, _SunGlossiness) * _SunReflectionIntensity;
                float sunVisi = smoothstep(-_SunTop, 0.0, sunHeight);    //地平線以下は見えないように
                waterColor.rgb += pow(sunSpec, 0.5) * _SunReflectionColor.rgb * (cloudAttenuation * 0.8);
                //月の反射
                float3 moonHalf = normalize(moonDir + viewDir + float3(0.0, _MoonTop, 0.0));
                float moonNdotH = saturate(dot(normalWS, moonHalf));
                float moonSpec = pow(moonNdotH, _MoonGlossiness) * _MoonReflectionIntensity;
                float moonVisi = smoothstep(-_MoonTop, 0.0, moonHeight); //地平線以下は見えないように
                waterColor.rgb += moonSpec * _MoonReflectionColor.rgb * moonVisi * cloudAttenuation;

                waterColor.a *= smoothstep(0.0, 0.1, pow(waterDepth, 1.75));   //境界線を薄くしてなじませる

                return waterColor;
            }
            ENDHLSL
        }
    }
}
