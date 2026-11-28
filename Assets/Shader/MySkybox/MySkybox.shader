Shader "Custom/MySkybox"
{
    Properties
    {
        [Header(SkyColor)]
        _DaytimeSkyColor ("昼間、空の色", Color) = (0.15, 0.45, 0.85, 1)
        _DaytimeHorizonColor ("昼間、水平線周りの色", Color) = (0.71, 0.86, 0.95, 1)
        _SunsetColor ("夕焼けの色", Color) = (0.95, 0.4, 0.15, 1)
        _NightSkyColor ("夜間、空の色", Color) = (0.2, 0.0, 0.43, 1)
        _NightHorizonColor ("夜間、水平線周りの色", Color) = (0.01, 0.1, 0.2, 1)

        [Header(Sun Moon)]
        _SunSize ("太陽の大きさ", Float) = 0.01
        _SunColor ("太陽の色", Color) = (1.0, 0.8, 0.8, 1)
        _MoonSize ("月の大きさ", Float) = 0.0075
        _MoonColor ("月の色", Color) = (0.8, 0.8, 0.8, 1)

        [Header(Star)]
        _StarDensity ("星の密度", Float) = 130.0
        _StarSize ("星の小ささ", Float) = 875
        _StarBrigftness ("星の明るさ", Float) = 2.0

        [Header(MilkyWay)]
        _MilkyWayBand ("天の川、位置", Vector) = (-0.25, 1.75, 1.0) 
        _MilkyWayBaseColor ("天の川、基本の色", Color) = (0.3, 0.45, 0.41, 1)
        _MilkyWayInColor ("天の川、内側の色", Color) = (0.6, 0.367, 0.446, 1)
        _MilkyWayOutColor ("天の川、外側の色", Color) = (0.35, 0.4, 0.65, 1)
        _MilkyWayIntensity ("天の川、濃さ", Float) = 1.0
        _MilkyWayWidth ("天の川、太さ", Float) = 0.25
        _MilkyWayStarDensity ("星の密度", Float) = 300.0
        _MilkyWayStarSize ("星の小ささ", Float) = 1250.0
        _MilkyWayStarBrigftness ("星の明るさ", Float) = 17.5
    }

    SubShader
    {
        Tags 
        {
            "RenderType" = "Background"             //描画属性         背景
            "Queue" = "Background"                  //描画順位属性     背景 
            "RenderPipeline" = "UniversalPipeline"  //シェーダー設定   URP
            "PreviewType" = "Skybox"                //プレビュー設定   スカイボックス
        }

        Cull Off        //両面描画
        ZWrite Off      //深度バッファには書き込まない

        Pass
        {
            HLSLPROGRAM

            #pragma vertex vert     //頂点シェーダー
            #pragma fragment frag   //ピクセルシェーダー

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"        
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"    //光源情報の取得可能にする
            #include "Star.hlsl"
            #include "MilkyWay.hlsl"

            struct Input    //情報取得
            {
                float4 positionOS : POSITION;       //ローカル頂点座標  
            };

            struct Output   //計算結果
            {
                float4 positionCS : SV_POSITION;    //クリップ座標
                float3 viewDir : TEXCOORD0;         //カメラの向き
            };

            CBUFFER_START(UnityPerMaterial) //GPUへ値をコピー
                float4 _DaytimeSkyColor;
                float4 _DaytimeHorizonColor;
                float4 _SunsetColor;
                float4 _NightSkyColor;
                float4 _NightHorizonColor;
                float _SunSize;
                float4 _SunColor;
                float _MoonSize;
                float4 _MoonColor;

                float _StarDensity;
                float _StarSize;
                float _StarBrigftness;

                float3 _MilkyWayBand;
                float4 _MilkyWayBaseColor;
                float4 _MilkyWayInColor;
                float4 _MilkyWayOutColor;
                float _MilkyWayIntensity;
                float _MilkyWayWidth;
                float _MilkyWayStarDensity;
                float _MilkyWayStarSize;
                float _MilkyWayStarBrigftness;
            CBUFFER_END

            float4x4 _StarRotationMatrix;


            //頂点シェーダー
            Output vert(Input input)
            {
                Output output;

                output.positionCS = TransformObjectToHClip(input.positionOS.xyz); //頂点座標をローカルからクリップ座標へ
                output.viewDir = input.positionOS.xyz;  //カメラを囲む巨大な球体のため、そのままカメラの向きになる

                return output;
            }


            //ピクセルシェーダー
            half4 frag(Output input) : SV_Target
            {
                float3 dir = normalize(input.viewDir);  //カメラ向きベクトルの長さを 1 に
                float horizon = saturate(dir.y);        //カメラの角度(高さ)を 0～1 に制限して取得

                Light mainLight = GetMainLight();           //光源の位置を取得
                float3 sunDir = normalize(mainLight.direction); //太陽の位置を取得
                float3 moonDir = -sunDir;                       //月の位置を取得

                float sunHeight = sunDir.y;    // 0付近 : 水平線あたり　1付近 : 真昼間　-1付近 : 真夜中
                
                //カメラ向きと 太陽、月 の関係性  0 : 真横　1 : 真正面　-1 : 真後ろ
                float sunDot = dot(dir, sunDir);
                float moonDot = dot(dir, moonDir);


                //色の境目のグラデーション  
                half3 daySky = lerp(_DaytimeHorizonColor.rgb, _DaytimeSkyColor.rgb, pow(horizon, 1.5));
                half3 nighetSky = lerp(_NightHorizonColor.rgb, _NightSkyColor.rgb, pow(horizon, 0.25));

                //空の明るさを変える
                float dirDayFactor = smoothstep(-0.15, 0.6, sunHeight + sunDot * 0.15);    //最後の要素で 太陽付近は明るく(値を大きく) 反対派暗く(値を小さく)
                half3 skyColor = lerp(nighetSky, daySky, dirDayFactor);     //一旦、色をつける

                //空の色を変える
                float sunsetHeightMask = saturate(1.0 - abs(sunHeight * 8.5));      //太陽が水平線近くか判定　高すぎor低すぎの場合 負に
                float sunDirMask = smoothstep(0.25, 1.0, sunDot);                 //太陽側なら 1
                float horizonMask = 1.0 - saturate(horizon * 0.5);                 //水平線に近いほど色を濃くする (値が 1 に近づく)
                float sunsetFactor = sunsetHeightMask * sunDirMask * pow(horizonMask, 0.75);   //割合を求める
                skyColor = pow(max(0.0, lerp(skyColor, _SunsetColor.rgb * 1.75, sunsetFactor * 0.9)), 1.75);    //夕焼け色を着色

                float3 rawRot = mul((float3x3)_StarRotationMatrix, dir);    //天体の回転の計算結果
                float3 rotation = length(rawRot) > 0.1 ? normalize(rawRot) : dir;   //エラー回避

                //星などの見やすさ
                float nightVisi = smoothstep(0.0, 0.725, dir.y);    //水平線よりも上のほうを見えるようにする
                nightVisi *= (1 - smoothstep( -0.5, 0.1, sunDir.y)) * pow(smoothstep(0.7, 1.0, 1 - dirDayFactor), 8);//明るい場所は薄くなるように

                //天の川描画
                skyColor += MilkyWay(_MilkyWayBand.xyz, rotation, _MilkyWayWidth, _MilkyWayIntensity, _MilkyWayBaseColor, _MilkyWayInColor, _MilkyWayOutColor) * nightVisi;
                
                //天の川周辺の星描画
                skyColor += MilkyWayStar(_MilkyWayBand.xyz, rotation, _MilkyWayWidth, _MilkyWayStarDensity, _MilkyWayStarSize, _MilkyWayStarBrigftness) * nightVisi;

                //その辺の星を描画
                skyColor += Star(rotation, _StarDensity, _StarSize,  _StarBrigftness) * nightVisi;

                //太陽の描画
                float sunDisc = smoothstep(1.0 - _SunSize * 0.08, 1.0 - _SunSize * 0.02, sunDot) * 15;       //本体
                float sunGlow = pow(saturate(sunDot), 32.0) * 0.3;      //太陽の輝き
                float sunVisi = smoothstep(-0.1, 0.0, sunHeight);       //本体の濃さを決める
                skyColor += (_SunColor.rgb * sunDisc * 3.0 + _SunColor.rgb * sunGlow) * sunVisi;        //結果を加算

                //月の描画
                float moonDisk = smoothstep(1.0 - _MoonSize * 0.06, 1.0 - _MoonSize * 0.02, moonDot) * 5;   //本体
                float moonGlow = pow(saturate(moonDot), 32.0) * 0.1;   //月の輝き
                float moonVisi = abs(smoothstep(-0.1, 1.0, moonDir.y));      //本体の濃さを決める
                skyColor += (_MoonColor.rgb * moonDisk * 2.0 + _MoonColor.rgb * moonGlow) * pow(moonVisi, 0.9);   //結果を加算

                return half4(skyColor, 1.0);    //最終的な結果を返す
            }
            ENDHLSL
        }
    }
}
