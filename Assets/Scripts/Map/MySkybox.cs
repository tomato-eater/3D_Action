using System;
using UnityEngine;

namespace Map
{
    /// <summary>
    /// 空の制御
    /// </summary>
    public class MySkybox : MonoBehaviour
    {

        [SerializeField]
        Light _sunLight;

        [SerializeField, Tooltip("回転させるか")]
        bool _autoRot = false;

        [SerializeField, Tooltip("何秒で1週させるか")]
        float _dayDurationInSeconds;

        [SerializeField, Tooltip("現在時刻 (0 : 真夜中　0.25 : 日の出　0.5 : 正午　0.75 : 日の入)"), Range(0.0f, 1.0f)]
        float _dayTime = 0.4f;

        [SerializeField, Tooltip("軌道の傾き")]
        float _orbit = 35.0f;
        [SerializeField, Tooltip("軌道の傾き")]
        float _compassDirection = 0.0f;

        private void OnValidate()
        {
            _sunLight = GetComponentInChildren<Light>();
            transform.rotation = Quaternion.Euler(0.0f, 0.0f, _orbit);
        }

        // Update is called once per frame
        void Update()
        {
            if (!_autoRot) return;

            if (_dayDurationInSeconds > 0.0f)
            {
                _dayTime += Time.deltaTime / _dayDurationInSeconds;
                if (_dayTime >= 1)
                    _dayTime -= 1;
            }

            float sunAngle = (_dayTime * 360.0f) - 90.0f;
            Quaternion dayRot = Quaternion.Euler(sunAngle, 0.0f, 0.0f);

            Quaternion r = Quaternion.Euler(0.0f, _compassDirection, _orbit);
            Quaternion rot = r * dayRot;

            _sunLight.transform.localRotation = rot;

            Matrix4x4 starMatrix = Matrix4x4.Rotate(Quaternion.Inverse(rot));
            Shader.SetGlobalMatrix("_StarRotationMatrix", starMatrix);
        }
    }

}
