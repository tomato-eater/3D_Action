Shader "Custom/CloudDome"
{
    Properties
    {
        [Header(Weather)]
        _CloudDensity ("雲の暑さ", Range(2.5, 50.0)) = 2.5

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
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DeclareDepthTexture.hlsl" //
            #include "../UsefulFunctions/FBM.hlsl"

            struct Input
            {
                float4 positionOS : POSITION;
            };

            struct Output
            {
                float4 positionCS : SV_POSITION;
                float3 localDir : TEXCOORD0;
                float4 screenPos : TEXCOORD1;
            };

            CBUFFER_START(UnityPerMaterial)
                float4 _CloudLightColor;
                float4 _CloudShadowColor;
                float4 _CloudSunsetColor;
                float4 _CloudNghtColor;
                float4 _WindSpeed;

                float _CloudDensity;
                float _CloudScale;
            CBUFFER_END

            //C#から値を受け取る　曇り具合
            float _CloudCoverage;

            Output vert(Input input)
            {
                Output output;
                output.positionCS = TransformObjectToHClip(input.positionOS.xyz);
                output.localDir = input.positionOS.xyz;
                output.screenPos = ComputeScreenPos(output.positionCS);
                return output;
            }

            half4 frag(Output input) : SV_Target
            {
                float3 dir = normalize(input.localDir);

                if(dir.y <= 0.0)
                {
                    discard;  
                }

                float2 screenUV = input.screenPos.xy / input.screenPos.w;
                float rawDepth = SampleSceneDepth(screenUV);
                //カメラからSkyboxを基準にした描画距離比率
                float depth01 = Linear01Depth(rawDepth, _ZBufferParams);
                //0.999よりも値が低い場合、何かが描画されている
                if(depth01 < 0.999)
                {
                    discard;
                }

                float2 skyUV = dir.xz / (dir.y); //位置の特定
                float3 cloudPos = float3(skyUV.x, 0.0, skyUV.y) * _CloudScale;    //頭上は大きく、遠くは小さくする
                cloudPos += _WindSpeed.xyz * _Time.y;   //風に流す

                 //雲の形を作る
                float baseNoise = FBM(cloudPos);
                float detailNoise = FBM(cloudPos * 2.5 + float3(1.2, 3.4, 5.6)) * 0.35;   //ふちをちじれさせる
                float rawCloud = baseNoise * 0.75 + detailNoise;    

                //太陽の位置を取得
                Light mainLight = GetMainLight();
                float3 sunDir = normalize(mainLight.direction);
                float sunHeight = sunDir.y;
                float sunDot = dot(dir, sunDir);

                float3 sunOffset = float3(sunDir.x, 0.0, sunDir.z) * 0.18;
                float sunSampleNoise = FBM(cloudPos + sunOffset) * 0.75 + detailNoise;

                //厚さの表現
                float threshold = 1.0 - _CloudCoverage * 0.85;  //端の方は薄くなるように
                float cloudAlpha = smoothstep(threshold - 0.03, threshold + 0.15, rawCloud);    //薄い箇所は透けさせる
                cloudAlpha = saturate(cloudAlpha * _CloudDensity);      
                float thickness = smoothstep(threshold - 0.1, threshold + 0.5, rawCloud);
                float rainDarkness = smoothstep(0.65, 1.0, _CloudCoverage) * 0.45;  //雲が多い時は全体的に暗くする
                float totalShadow = saturate(thickness * 0.357 + rainDarkness);     //立体感のある影をつける

                half3 color = lerp(_CloudLightColor.rgb, _CloudShadowColor.rgb, totalShadow);   //一旦着色
                float silverLining = pow(saturate(sunDot), 8.0) * (1.0 - thickness * 0.7) * 0.6;//日光による反射で明るく
                color += _CloudLightColor.rgb * silverLining * saturate(sunHeight + 0.3);

                //夕焼け色を着色
                float sunsetMask = saturate(1.0 - abs(sunHeight * 3.5)) * smoothstep(-0.2, 0.8, sunDot);
                sunsetMask *= 1 - smoothstep(0.75, 1.0, _CloudCoverage); //曇り具合で夕日色を弱く
                color = lerp(color, _CloudSunsetColor.rgb, sunsetMask * (1.0 - totalShadow * 0.4) * 0.85);
                //夜間の色
                half3 nightColor = _CloudNghtColor.rgb * lerp(1.3, 0.5, totalShadow);

                //日中と夜間　の色を混ぜる
                float dayFactor = smoothstep(-0.2, 0.25, sunHeight);
                color = lerp(nightColor, color, dayFactor);

                return half4(color, cloudAlpha);
            }
            ENDHLSL
        }
    }
}
