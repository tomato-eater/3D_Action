Shader "Custom/Sea"
{
    Properties
    {
        [Header(WatweColor)]
        _ShallowColor ("浅瀬の色", Color) = (0.05, 0.55, 0.6, 0.45)
        _DeepColor ("深海の色", Color) = (0.01, 0.08, 0.2, 0.98) 

        [Header(Depth and Foam)]
        _DeepJudgment ("深海判定の距離", Float) = 15.0

        [Header(Waves)]
        _WaveSpeed ("波の速さ", Float) = 1.0
        _WaveHeight ("波の高さ", Float) = 0.04
        _WaveFrequence ("波の細かさ", Float) = 0.15

        [Header(Ripples)]
        _RipplesScale ("さざ波の密度", Float) = 1.5
        _RipplesStrength ("さざ波の高さ", Float) = 0.25

        [Header(Gloss)]
        _GlossSharpness ("月や太陽の反射の鋭さ", Float) = 1000
        _GlossIntensity ("反射の強さ", Float) = 3.0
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
            };

            CBUFFER_START(UnityPerMaterial)
                float4 _ShallowColor;
                float4 _DeepColor;
                float _DeepJudgment;

                float _WaveSpeed;
                float _WaveHeight;
                float _WaveFrequence;

                float _RipplesScale;
                float _RipplesStrength;
                float _GlossSharpness;
                float _GlossIntensity;
            CBUFFER_END

            Output vert(Input input)
            {
                Output output;

                output.positionWS = TransformObjectToWorld(input.positionOS.xyz);

                //カメラが遠いほど影響力を下げる
                float dist = distance(_WorldSpaceCameraPos, output.positionWS);
                float distanceFade = saturate(1.0 - dist * 0.002);

                //波の表現
                float wave = IrregularWave(output.positionWS.xz * _WaveFrequence, _Time.y * _WaveSpeed);
                output.positionWS.y += wave * _WaveHeight * distanceFade;  //高さをつける

                output.positionCS = TransformWorldToHClip(output.positionWS);
                output.screenPos = ComputeScreenPos(output.positionCS);

                return output;
            }



            half4 frag(Output input) : SV_Target
            {
                float time = _Time.y * _WaveSpeed;

                //深度を測る
                float2 screenUV = input.screenPos.xy / input.screenPos.w;   //画面上でのUV座標
                float rawDepth = SampleSceneDepth(screenUV);
                float sceneEyeDepth = LinearEyeDepth(rawDepth, _ZBufferParams); //カメラから地面
                float surfaceEyeDepth = input.screenPos.w;                      //カメラから水面
                float waterDepth = max(0.0, sceneEyeDepth - surfaceEyeDepth);

                //深さで色を混ぜる
                float depthRatio = saturate(waterDepth / max(0.01, _DeepJudgment));
                half4 waterColor = lerp(_ShallowColor, _DeepColor, depthRatio);

                //波の法線
                float2 rippleUV = input.positionWS.xz * _RipplesScale;
                float eps = 0.05;   //少しずらす
                float hCenter = IrregularWave(rippleUV, time * 1.5);
                float hRight = IrregularWave(rippleUV + float2(eps, 0.0), time * 1.5);
                float hUp = IrregularWave(rippleUV + float2(0.0, eps), time * 1.5);

                float3 normalWS = normalize(float3(
                    (hCenter - hRight) * _RipplesStrength / eps,
                    1.0,
                    (hRight - hUp) *_RipplesStrength / eps
                ));
                
                //太陽・月の反射
                Light mainLight = GetMainLight();
                float3 viewDir = normalize(_WorldSpaceCameraPos  - input.positionWS);


                float3 halfVector = normalize(mainLight.direction + viewDir);
                float NdotH = saturate(dot(normalWS, halfVector));
                float specular = pow(NdotH, _GlossSharpness) * _GlossIntensity * 0.1;

                halfVector = normalize(-mainLight.direction + viewDir);
                NdotH = saturate(dot(normalWS, halfVector));
                specular += pow(NdotH, _GlossSharpness) * _GlossIntensity;

                waterColor.rgb += specular * mainLight.color;

                return waterColor;
            }
            ENDHLSL
        }
    }
}
