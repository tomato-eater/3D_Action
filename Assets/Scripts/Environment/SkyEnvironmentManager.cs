using UnityEngine;

namespace Environment
{
    /// <summary>
    /// 天候・時間帯を管理するクラス
    /// </summary>
    public class SkyEnvironmentManager : MonoBehaviour
    {
        [SerializeField] 
        private Light _light;
        [SerializeField] 
        private Transform _playerTransform;
        [SerializeField] 
        private Transform _cloudTransform;

        [Header("マテリアル")]
        [SerializeField] 
        private Material _cloudMaterial;
        [SerializeField] 
        private Material _oceanMaterial;

        [Header("サイクル")]
        [SerializeField, Tooltip("一周に掛ける時間")] 
        private float _dayDurationInSeconds = 360.0f;
        [SerializeField, Range(0.0f, 1.0f), Tooltip("0.0：夜中 0.25：日の出 0.5：昼間 0.75：日の入")]
        private float _timeOfDay = 0.65f;
        [SerializeField, Range(-60.0f, 60.0f), Tooltip("南中高度")]
        private float _orbit = 35.0f;
        [SerializeField, Range(0.0f, 360.0f), Tooltip("軸の傾き")]
        private float __compassDirection = 0.0f;

        [Header("光の色")]
        [SerializeField, Tooltip("日中")]
        private Color _dayLightColor = new(1.0f, 0.9568f, 0.8392157f, 1.0f);
        [SerializeField, Tooltip("夕焼け時")]
        private Color _sunsetLightColor = new(1.0f, 0.45f, 0.15f, 1.0f);
        [SerializeField, Tooltip("夜間")]
        private Color _nughtLightColor = new(0.065f, 0.1f, 0.17f, 1.0f);

        [Header("雲")]
        [SerializeField, Range(0.0f, 1.0f), Tooltip("雲の量")]
        private float _cloudiness = 0.25f;


        private void Start()
        {
            if (!_light) Debug.LogError($"{name} にて Light が未割当", this);
            if (!_playerTransform) Debug.LogError($"{name} にて PlayerのTransform が未割当", this);
            if (!_cloudTransform) Debug.LogError($"{name} にて 雲のTranssform が未割当", this);

            if (!_cloudMaterial) Debug.LogError($"{name} にて 雲のMaterial が未割当", this);
            if (!_oceanMaterial) Debug.LogError($"{name} にて 海のMaterial が未割当", this);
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
            if (_light)
            {
                //回転の軸
                Quaternion rot = Quaternion.Euler(0.0f, __compassDirection, _orbit);

                //回転量
                float sunAngle = (_timeOfDay * 360.0f) - 90.0f;
                Quaternion dayRot = Quaternion.Euler(sunAngle, 0.0f, 0.0f);

                rot *= dayRot;

                //回転を適応
                _light.transform.rotation = rot;

                //Shaderにも回転量を渡す
                Matrix4x4 starMatrix = Matrix4x4.Rotate(Quaternion.Inverse(rot));
                Shader.SetGlobalMatrix("_StarRotationMatrix", starMatrix);

                //日の高さに応じて光の色を変える
                float sunHeight = _light.transform.forward.y;
                float dayFactor = Mathf.InverseLerp(0.7f, 0.9f, Mathf.Clamp01(1.0f - sunHeight));
                float sunsetFactor = Mathf.Clamp01(1.0f - Mathf.Abs(sunHeight * 4.0f));

                Color lightColor = Color.Lerp(_nughtLightColor, _dayLightColor, dayFactor);
                lightColor = Color.Lerp(lightColor, _sunsetLightColor, sunsetFactor);
                _light.color = lightColor;
            }

            //海　雲　等のマテリアルに情報を渡す
            Shader.SetGlobalFloat("_CloudCoverage", _cloudiness);

            //雲をPlayerに追従
            if(_playerTransform && _cloudTransform)
            {
                Vector3 position = _playerTransform.position;
                //高さは考慮しない
                position.y = _cloudTransform.position.y;
                _cloudTransform.position = position;
            }
        }
    }

}