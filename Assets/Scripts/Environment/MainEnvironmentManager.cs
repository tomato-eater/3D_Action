using MyShader;
using Unity.Mathematics;
using UnityEngine;
using UnityEngine.UIElements;

namespace Environment
{
    /// <summary>
    /// 天候・時間帯を管理するクラス
    /// </summary>
    public class MainEnvironmentManager : MonoBehaviour
    {
        [SerializeField] 
        private Light _light;
        [SerializeField] 
        private Transform _cloudTransform;
        [SerializeField, HideInInspector]
        private Camera _camera;

        [Header("サイクル")]
        [SerializeField, Tooltip("一周に掛ける時間")] 
        private float _dayDurationInSeconds = 360.0f;
        [SerializeField, Range(0.0f, 1.0f), Tooltip("0.0：夜中 0.25：日の出 0.5：昼間 0.75：日の入")]
        private float _timeOfDay = 0.65f;
        [SerializeField, Range(-60.0f, 60.0f), Tooltip("南中高度")]
        private float _orbit = 35.0f;
        [SerializeField, Range(0.0f, 360.0f), Tooltip("軸の傾き")]
        private float __compassDirection = 0.0f;

        [Header("海の波")]
        [SerializeField, Tooltip("波の方向")]
        private Vector2 _waveDirection = new(-0.2f, 1.0f);
        [SerializeField, Tooltip("波の速さ")]
        private float _waveSpeed = 1.2f;
        [SerializeField, Tooltip("波の高さ")]
        private float _waveHeight = 0.3f;
        [SerializeField, Tooltip("押し出し具合")]
        private float _waveSteepness = 0.25f;
        [SerializeField, Tooltip("波の細かさ")]
        private float _waveFrequency = 0.25f;

        [Header("光の色")]
        [SerializeField, Tooltip("日中")]
        private Color _dayLightColor = new(1.0f, 0.9568f, 0.8392157f, 1.0f);
        [SerializeField, Tooltip("夕焼け時")]
        private Color _sunsetLightColor = new(1.0f, 0.45f, 0.15f, 1.0f);
        [SerializeField, Tooltip("夜間")]
        private Color _nightLightColor = new(0.065f, 0.1f, 0.17f, 1.0f);

        [Header("霧の色")]
        [SerializeField, Tooltip("日中")]
        private Color _dayFogColor = new(0.65f, 0.82f, 0.95f);
        [SerializeField, Tooltip("夕焼け時")]
        private Color _sunsetFogColor = new(0.85f, 0.45f, 0.25f);
        [SerializeField, Tooltip("夜間")]
        private Color _nightFogColor = new(0.02f, 0.04f, 0.17f);

        [Header("雲")]
        [SerializeField, Range(0.0f, 1.0f), Tooltip("雲の量")]
        private float _cloudiness = 0.25f;

        [Header("霧　通常時")]
        [SerializeField]
        private float _normalFogStart = 300.0f;
        [SerializeField]
        private float _normalFogEnd = 1500.0f;

        /// <summary>
        /// 太陽の高さの微調整
        /// </summary>
        private const float POSITIONADJUSTMENT = 0.08f;

        /// <summary>
        /// Shaderに値を渡す用の関数
        /// </summary>
        private ShaderSet _shader = new();

        private void OnValidate()
        {
            _camera = Camera.main;
        }
        private void Start()
        {
            if (!_light) Debug.LogError($"{name} にて Light が未割当", this);
            if (!_cloudTransform) Debug.LogError($"{name} にて 雲のTransform が未割当", this);

            _shader.Cloud(_cloudiness);
        }

        // Update is called once per frame
        void Update()
        {
            //時間経過
            if(Application.isPlaying && _dayDurationInSeconds > 0)
            {
                _timeOfDay += Time.deltaTime / _dayDurationInSeconds;
                _timeOfDay %= 1.0f;
            }

            //空の回転
            //回転の軸
            Quaternion rot = Quaternion.Euler(0.0f, __compassDirection, _orbit);
            //回転量
            float sunAngle = (_timeOfDay * 360.0f) - 90.0f;
            Quaternion dayRot = Quaternion.Euler(sunAngle, 0.0f, 0.0f);
            rot *= dayRot;

            if (_light)
            {
                //回転を適応    
                _light.transform.rotation = rot;

                //日の高さに 雲の量 応じて 色 強さ を変える
                float sunHeight = _light.transform.forward.y + POSITIONADJUSTMENT;
                float dayFactor = Mathf.InverseLerp(0.9f, 1.0f, Mathf.Clamp01(1.0f - sunHeight));
                float sunsetFactor = Mathf.Clamp01(1.0f - Mathf.Abs(sunHeight * 4.0f)) * dayFactor;
                float cloudFactor = Mathf.InverseLerp(0.1f, 0.3f, 1 - _cloudiness);

                //時間帯に合わせて明るさを変える
                RenderSettings.ambientIntensity = Mathf.Lerp(0.25f, 1.0f, dayFactor);
                //曇り具合に合わせて光の強さを変える
                _light.intensity = Mathf.Lerp(0.1f, 1.0f, cloudFactor);

                //ライトの色
                Color lightColor = Color.Lerp(_nightLightColor, _dayLightColor, dayFactor);
                lightColor = Color.Lerp(lightColor, _sunsetLightColor, sunsetFactor);
                _light.color = lightColor;
                //霧の色
                Color fogColor = Color.Lerp(_nightFogColor, _dayFogColor, dayFactor);
                fogColor = Color.Lerp(fogColor, _sunsetFogColor, sunsetFactor * cloudFactor);

                RenderSettings.fogColor = fogColor;
            }

            //雲をカメラに追従
            if(_camera && _cloudTransform)
            {
                Vector3 position = _camera.transform.position;
                //高さは考慮しない
                position.y = _cloudTransform.position.y;
                _cloudTransform.position = position;
            }


            //Shaderに値を渡す
            Matrix4x4 earthMatrix = Matrix4x4.Rotate(Quaternion.Inverse(rot));
            _shader.Earth(earthMatrix);
            _shader.Ocean(_waveDirection, _waveSpeed, _waveHeight, _waveSteepness, _waveFrequency);

            
        }

        /// <summary>
        /// 波の高さを計算
        /// </summary>
        /// <returns></returns>
        float GetWaveHeight()
        {
            Vector2 dir1 = _waveDirection.sqrMagnitude > 0.01f ? _waveDirection : new Vector2(1.0f, 0.0f);
            Vector2 dir2 = new Vector2(dir1.x * 0.8f - dir1.y * 0.6f, dir1.x * 0.6f + dir1.y * 0.8f);
            Vector2 dir3 = new Vector2(dir1.x * 0.9f - dir1.y * 0.4f, dir1.x * 0.4f + dir1.y * 0.9f);

            return 0;
        }

        Vector4 GerstnerWave(Vector2 posXZ, Vector2 dir)
        {
            dir = dir.normalized;
            //float phase
            return Vector4.zero;

        }
    }

}