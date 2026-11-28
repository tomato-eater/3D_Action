Shader "Custom/TestURP"
{
    
    Properties
    {
        [Header(Water Colors)]
        _ShallowColor ("浅瀬の色（エメラルド系）", Color) = (0.05, 0.45, 0.5, 0.85)
        _DeepColor ("深海の色（深い紺色）", Color) = (0.01, 0.06, 0.15, 0.98)
        _SkyReflectionColor ("空の反射色（水平線付近）", Color) = (0.45, 0.65, 0.85, 1.0)
        _FoamColor ("波打ち際の泡の色", Color) = (0.9, 0.95, 1.0, 0.8)

        [Header(Depth and Foam)]
        _DepthMaxDistance ("深海になる水深 (m)", Float) = 15.0
        _FoamDistance ("岸辺の泡の幅 (m)", Float) = 1.0

        [Header(Big Waves)]
        _WaveSpeed ("うねりの速さ", Float) = 1.2
        _WaveHeight ("うねりの高さ", Float) = 0.4
        _WaveFrequency ("うねりの大きさ", Float) = 0.15

        [Header(Small Ripples)]
        _RippleScale ("細かいさざ波の密度", Float) = 1.5
        _RippleStrength ("さざ波の凹凸の強さ", Range(0.01, 1.0)) = 0.25

        [Header(Sun and Moon Reflection)]
        _Glossiness ("太陽・月の反射の鋭さ", Range(50, 2000)) = 600
        _ReflectionIntensity ("反射の明るさ", Range(0.1, 10.0)) = 3.0
        _FresnelPower ("空の反射の強さ（フレネル）", Range(1.0, 10.0)) = 4.0
    }

    SubShader
    {
        Tags { "RenderType"="Transparent" "Queue"="Transparent" "RenderPipeline"="UniversalPipeline" }
        Blend One OneMinusSrcAlpha
        ZWrite Off

        Pass
        {
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile_fog

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DeclareDepthTexture.hlsl"

            struct Attributes
            {
                float4 positionOS : POSITION;
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float3 positionWS : TEXCOORD0;
                float4 screenPos  : TEXCOORD1;
                float fogFactor   : TEXCOORD2;
            };

            CBUFFER_START(UnityPerMaterial)
                float4 _ShallowColor;
                float4 _DeepColor;
                float4 _SkyReflectionColor;
                float4 _FoamColor;
                float _DepthMaxDistance;
                float _FoamDistance;
                float _WaveSpeed;
                float _WaveHeight;
                float _WaveFrequency;
                float _RippleScale;
                float _RippleStrength;
                float _Glossiness;
                float _ReflectionIntensity;
                float _FresnelPower;
            CBUFFER_END

            TEXTURE2D(_CameraOpaqueTexture);
            SAMPLER(sampler_CameraOpaqueTexture);

            // 複数の波を重ね合わせてリアルな水面の高さを計算する関数（FBM風）
            float CalculateWaveHeight(float2 pos, float time)
            {
                float h = 0.0;
                // 異なる方向と周波数で波を重ねる
                h += sin(pos.x * 1.0 + pos.y * 0.5 + time * 1.1) * 0.5;
                h += sin(pos.x * -0.7 + pos.y * 1.3 + time * 1.4) * 0.35;
                h += sin(pos.x * 2.1 - pos.y * 1.8 + time * 2.0) * 0.15;
                h += cos(pos.x * 3.7 + pos.y * 2.9 - time * 2.5) * 0.08;
                return h;
            }

            Varyings vert(Attributes input)
            {
                Varyings output;
                float3 positionWS = TransformObjectToWorld(input.positionOS.xyz);

                // カメラから離れるほど大きな頂点のうねりを減衰させる（遠くの破綻防止）
                float distToCamera = distance(_WorldSpaceCameraPos, positionWS);
                float waveAttenuation = saturate(1.0 - distToCamera / 500.0);

                // 頂点の上下運動
                float time = _Time.y * _WaveSpeed;
                float wave = CalculateWaveHeight(positionWS.xz * _WaveFrequency, time);
                positionWS.y += wave * _WaveHeight * waveAttenuation;

                output.positionWS = positionWS;
                output.positionCS = TransformWorldToHClip(positionWS);
                output.screenPos = ComputeScreenPos(output.positionCS);
                output.fogFactor = ComputeFogFactor(output.positionCS.z);
                return output;
            }

            half4 frag(Varyings input) : SV_Target
            {
                float time = _Time.y * _WaveSpeed;

                // 1. 細かいさざ波の法線（水面の傾き）を数式から自動生成
                // わずかにずらした3点の高さの差から傾き（法線ベクトル）を求める
                float2 uv = input.positionWS.xz * _RippleScale;
                float eps = 0.05;
                float hCenter = CalculateWaveHeight(uv, time * 1.5);
                float hRight  = CalculateWaveHeight(uv + float2(eps, 0), time * 1.5);
                float hUp     = CalculateWaveHeight(uv + float2(0, eps), time * 1.5);

                float3 normalWS = normalize(float3(
                    (hCenter - hRight) * _RippleStrength / eps,
                    1.0,
                    (hCenter - hUp) * _RippleStrength / eps
                ));

                // 2. 視線ベクトルとフレネル効果（角度によって空を反射する度合い）
                float3 viewDir = normalize(_WorldSpaceCameraPos - input.positionWS);
                float NdotV = saturate(dot(normalWS, viewDir));
                float fresnel = pow(1.0 - NdotV, _FresnelPower);

                // 3. 水深による色の変化（浅瀬〜深海）
                float2 screenUV = input.screenPos.xy / input.screenPos.w;
                float rawDepth = SampleSceneDepth(screenUV);
                float sceneEyeDepth = LinearEyeDepth(rawDepth, _ZBufferParams);
                float surfaceEyeDepth = input.screenPos.w;
                // 地面が遠すぎる（何もない）場合でも破綻しないようクランプ
                float waterDepth = max(0.0, sceneEyeDepth - surfaceEyeDepth);

                float depthRatio = saturate(waterDepth / _DepthMaxDistance);
                half4 baseWaterColor = lerp(_ShallowColor, _DeepColor, depthRatio);

                // 4. 空の反射（フレネル）を合成
                half3 waterRGB = lerp(baseWaterColor.rgb, _SkyReflectionColor.rgb, fresnel * 0.85);

                // 5. 岸辺の白い泡（少しノイズで揺らす）
                float foamNoise = sin(uv.x * 5.0 + time) * cos(uv.y * 5.0 - time) * 0.25;
                float foamFactor = saturate(1.0 - (waterDepth + foamNoise) / _FoamDistance);
                foamFactor = smoothstep(0.2, 0.8, foamFactor);
                waterRGB = lerp(waterRGB, _FoamColor.rgb, foamFactor * _FoamColor.a);

                // 6. 太陽・月のリアルな反射（鏡面反射）
                Light mainLight = GetMainLight();
                float3 halfVector = normalize(mainLight.direction + viewDir);
                float NdotH = saturate(dot(normalWS, halfVector));
                float specular = pow(NdotH, _Glossiness) * _ReflectionIntensity;
                
                // ライトの色（昼の太陽光・夜の月明かり）を乗算
                waterRGB += specular * mainLight.color;

                // 7. Unityのフォグ（霧）を適用して水平線を空に馴染ませる
                waterRGB = MixFog(waterRGB, input.fogFactor);

                // 浅瀬は少し透けさせ、深い場所や水平線は不透明にする
                float alpha = lerp(baseWaterColor.a, 1.0, saturate(depthRatio + fresnel));

                return half4(waterRGB, alpha);
            }
            ENDHLSL
        }
    }
}
