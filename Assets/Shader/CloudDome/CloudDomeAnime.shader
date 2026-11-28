Shader "Custom/CloudDomeAnime"
{
    Properties
    {
        [Header(Weather)]
        _CloudCoverage ("雲の量 0:快晴 0.5:晴れ 0.8:曇り 1.0:雨", Range(0.0, 1.0)) = 0.45
        _CloudDensity ("雲の暑さ", Float) = 1.0

        [Header(CloudColor)]
        _CloudLightColor ("明るい箇所の色", Color) = (1.0, 0.98, 0.95, 1)
        _CloudShadowColor ("暗い箇所の色", Color) = (0.35, 0.4, 0.48, 1)
        _CloudSunsetColor ("夕焼けに染まったときの色", Color) = (0.95, 0.45, 0.2, 1)
        _CloudNghtColor ("夜の雲の色", Color) = (0.11, 0.13, 0.2, 1)

        [Header(ShapeWind)]
        _CloudScale ("雲の小ささ", Float) = 3.5
        _WindSpeed ("流れる速度", Vector) = (0.02, 0.0, 0.015, 0)
    }

    SubShader
    {
        Tags 
        { 
            "RenderType" = "Transparent"    //部分的な透明
            "Queue" = "Transparent-100"     //同種のシェーダーより早めに描画
            "RenderPipeline" = "UniversalPipeline" 
        }

        Cull Front  //内側のみ描画
        ZWrite Off  //深度バッファには書き込まない
        Blend SrcAlpha OneMinusSrcAlpha //描画する色 * 描画するAlpha + 描画されてる色 * (1 - 描画するAlpha) //半透明にした時、違和感なく描画できる

        Pass
        {
            HLSLPROGRAM

            #pragma vertex vert
            #pragma fragment frag

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"    //光源情報の取得可能にする
            #include "../UsefulFunctions/FBM.hlsl"

            struct Input
            {
                float4 positionOS : POSITION;
            };

            struct Output
            {
                float4 positionCS : SV_POSITION;
                float3 localDir : TEXCOORD0;
            };

            CBUFFER_START(UnityPerMaterial) //GPUへ値をコピー
                float _CloudCoverage;
                float _CloudDensity;
                float4 _CloudLightColor;
                float4 _CloudShadowColor;
                float4 _CloudSunsetColor;
                float4 _CloudNghtColor;
                float _CloudScale;
                float4 _WindSpeed;
            CBUFFER_END

            Output vert(Input input)
            {
                Output output;
                output.positionCS = TransformObjectToHClip(input.positionOS.xyz);
                output.localDir = input.positionOS.xyz;
                return output;
            }

            half4 frag(Output input) : SV_Target
            {
                float3 dir = normalize(input.localDir);

                if(dir.y <= 0.0)
                {
                    discard;  
                }

                float2 skyUV = dir.xz / (dir.y); //位置の特定
                float3 cloudPos = float3(skyUV.x, 0.0, skyUV.y) * _CloudScale;    //頭上は大きく、遠くは小さくする
                cloudPos += _WindSpeed.xyz * _Time.y;   //風に流す

                 //雲の形を作る
                float baseNoise = FBM(cloudPos);
                float detailNoise = FBM(cloudPos * 2.5 + float3(1.2, 3.4, 5.6)) * 0.35;   //ふちをちじれさせる
                float rawCloud = baseNoise * 0.8 + detailNoise;    

                //太陽の位置を取得
                Light mainLight = GetMainLight();
                float3 sunDir = normalize(mainLight.direction);
                float sunHeight = sunDir.y;
                float sunDot = dot(dir, sunDir);

                float3 sunOffset = float3(sunDir.x, 0.0, sunDir.z) * 0.22;
                float sunSampleNoise = FBM(cloudPos + sunOffset) * 0.8 + detailNoise;

                //厚さの表現
                float threshold = 1.0 - _CloudCoverage * 0.85;  //端の方は薄くなるように
                float cloudAlpha = smoothstep(threshold - 0.03, threshold + 0.05, rawCloud);    //薄い箇所は透けさせる
                cloudAlpha = saturate(cloudAlpha * _CloudDensity);      
                float thickness = smoothstep(threshold - 0.05, threshold + 0.35, rawCloud);
                float rainDarkness = smoothstep(0.65, 1.0, _CloudCoverage) * 0.45;  //雲が多い時は全体的に暗くする
                float rawShadow = saturate(thickness * 0.357 + rainDarkness);     //立体感のある影をつける

                float toomShadow1 = smoothstep(0.375, 0.4, rawShadow); //明るい場所と影の境目
                float toonShadoe2 = smoothstep(0.7, 0.95, rawShadow);  //影とさらに暗い影の境目
                float toonShadow = toomShadow1 * 0.8 + toonShadoe2 * 0.2;

                half3 color = lerp(_CloudLightColor.rgb, _CloudShadowColor.rgb,  toonShadow);   //一旦着色
                float rimMask = (1.0 - smoothstep(threshold + 0.02, threshold + 0.12, rawCloud)) * smoothstep(0.2, 0.9, sunDot);    //日光による反射で明るく
                color += _CloudLightColor.rgb * rimMask * 0.5 * saturate(sunHeight + 0.3);

                //夕焼け色を着色
                float sunsetMask = saturate(1.0 - abs(sunHeight * 3.5)) * smoothstep(-0.2, 0.8, sunDot);    //太陽の傾き具合で着色度を変える
                sunsetMask *= 1 - smoothstep(0.75, 1.0, _CloudCoverage); //曇り具合で夕日色を弱く
                color = lerp(color, _CloudSunsetColor.rgb, sunsetMask * (1.0 - toonShadow * 0.3) * 0.9);
                //夜間の色
                half3 nightColor = _CloudNghtColor.rgb * lerp(1.3, 0.6, toonShadow);

                //日中と夜間　の色を混ぜる
                float dayFactor = smoothstep(-0.2, 0.25, sunHeight);
                color = lerp(nightColor, color, dayFactor);

                return half4(color, cloudAlpha);
            }
            ENDHLSL
        }
    }
}
