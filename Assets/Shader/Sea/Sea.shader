Shader "Custom/Sea"
{
    Properties
    {
        [Header(WaterColor)]
        _ShallowColor ("浅瀬の色", Color) = (0.05, 0.55, 0.6, 0.3)
        _DeepColor ("深海の色", Color) = (0.0, 0.21, 0.38, 0.98) 
        _DepthDistance ("深海判定の距離", Float) = 20.0
        _WeavColor ("さざ波の色", Color) = (0.0, 0.3, 0.3, 0.0)

        [Header(Wave)]
        _WaveDirection ("波の方向", Vector) = (-0.25, 1.0, 0.0, 0.0)
        _WaveSpeed ("波の速さ", Float) = 1.2
        _WaveHeight ("波の高さ", Float) = 0.35
        _WaveSteepness ("押し出し具合", Float) = 0.35
        _WaveFrequency ("波の細かさ", Float) = 0.25

        [Header(Ripples)]
        _RippleScale ("さざ波の密度", Float) = 1.5
        _RippleStrength ("凹凸の強さ", Float) = 0.25

        [Header(Reflection)]
        _Glossiness ("光の反射の鋭さ", Float) = 600
        _ReflectionIntensity ("反射の明るさ", Float) = 3.0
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
                float _DepthDistance;
                float4 _WeavColor;
                
                float4 _WaveDirection;
                float _WaveSpeed;
                float _WaveHeight;
                float _WaveSteepness;
                float _WaveFrequency;
                
                float _RippleScale;
                float _RippleStrength;

                float _Glossiness;
                float _ReflectionIntensity;

            CBUFFER_END

            Output vert(Input input)
            {
                Output output;

                float3 positionWS = TransformObjectToWorld(input.positionOS.xyz);

                //カメラ距離に応じて波の高さを減らす
                float dist = distance(_WorldSpaceCameraPos, positionWS);
                float distanceFade = saturate(1.0 - dist * 0.005);

                //ゲルストナー波の方向になるもの
                float2 dir1 = length(_WaveDirection.xy) > 0.01 ?  _WaveDirection.xy : float2(1.0, 0.0);
                float2 dir2 = float2(dir1.x * 0.8 - dir1.y * 0.6, dir1.x * 0.6 + dir1.y * 0.8);
                float2 dir3 = float2(dir1.x * 0.9 - dir1.y * 0.4, dir1.x * 0.4 + dir1.y * 0.9);
                //ゲルストナー波
                float4 w1 = GerstnerWave(positionWS.xz, dir1, _WaveSteepness * 0.5, _WaveFrequency      , _WaveSpeed      , _Time.y);
                float4 w2 = GerstnerWave(positionWS.xz, dir2, _WaveSteepness * 0.3, _WaveFrequency * 1.6, _WaveSpeed * 1.6, _Time.y);
                float4 w3 = GerstnerWave(positionWS.xz, dir3, _WaveSteepness * 0.2, _WaveFrequency * 0.7, _WaveSpeed * 0.7, _Time.y);
                //波立たせる
                positionWS += (w1.xyz + w2.xyz + w3.xyz) * (_WaveHeight * 0.5) * distanceFade;

                output.positionWS = positionWS;
                output.positionCS = TransformWorldToHClip(positionWS);
                output.screenPos = ComputeScreenPos(output.positionCS);
                output.waveCrest = w1.w + w2.w;

                return output;
            }

            half4 frag(Output input) : SV_Target
            {
                float time = _Time.y * _WaveSpeed;
                float3 viewDir = normalize(_WorldSpaceCameraPos - input.positionWS); // カメラへの視線方向
                float dist = distance(_WorldSpaceCameraPos, input.positionWS);       //カメラとの距離を測る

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

                //遠くのさざ波は色の影響力を下げる
                float distanceFade = saturate(1.0 - dist * 0.005);
                //さざ波を着色
                waterColor += saturate(dot(normalWS * distanceFade, viewDir)) * _WeavColor;

                //光の反射
                Light mainLight = GetMainLight();
                float3 halfVector = normalize(mainLight.direction + viewDir);       // 光と視線の中間ベクトル
                
                float NdotH = saturate(dot(normalWS, halfVector));
                float specular = pow(NdotH, _Glossiness) * max(0.0, _ReflectionIntensity);

                // ライトの色を加算
                waterColor.rgb += specular * mainLight.color;


                waterColor.a *= smoothstep(0.0, 0.1, pow(waterDepth, 1.75));   //境界線を薄くしてなじませる

                return waterColor;
            }
            ENDHLSL
        }
    }
}
