using UnityEngine;

namespace MyShader
{
    /// <summary>
    /// ©ìƒVƒF[ƒ_[‚É’l‚ğ“n‚·‚½‚ß‚ÌƒNƒ‰ƒX
    /// </summary>
    public class ShaderSet
    {
        /////////////////////////////////////////////////////////////////////////////////////////////////////////
        
        /// <summary>
        /// Shader‚É’l‚ğ“n‚·@’n‹…‚Ì‰ñ“]‹ï‡
        /// </summary>
        private static readonly int EarthRot = Shader.PropertyToID("_EarthRotationMatrix");
        /// <summary>
        /// ’n‹…‚ÌXV
        /// </summary>
        /// <param name="earthMatrix">’n‹…‚Ì‰ñ“]</param>
        public void Earth(Matrix4x4 earthMatrix)
        {
            Shader.SetGlobalMatrix(EarthRot, earthMatrix);
        }

        /////////////////////////////////////////////////////////////////////////////////////////////////////////

        /// <summary>
        /// Shader‚É’l‚ğ“n‚·@‰_‚ÌŠ„‡
        /// </summary>
        private static readonly int CloudCove = Shader.PropertyToID("_CloudCoverage");
        /// <summary>
        /// •ÏX‘O‚Ì’l
        /// </summary>
        private float _cloudValue = 0.0f;
        /// <summary>
        /// ‰_‚Ì—Ê‚Ì•ÏX
        /// </summary>
        /// <param name="value">XVŒã‚Ì‰_‚Ì—Ê</param>
        public void Cloud(float value)
        {
            if (_cloudValue != value)
            {
                _cloudValue = value;
                Shader.SetGlobalFloat(CloudCove, _cloudValue);
            }
        }

        /////////////////////////////////////////////////////////////////////////////////////////////////////////

        /// <summary>
        /// Shader‚É’l‚ğ“n‚·@”g‚Ì•ûŒü
        /// </summary>
        private static readonly int WaveDir = Shader.PropertyToID("_WaveDirection");
        /// <summary>
        /// ”g‚Ì•ûŒü
        /// </summary>
        private Vector2 _waveDirection = Vector2.zero;

        /// <summary>
        /// Shader‚É’l‚ğ“n‚·@”g‚Ì‘¬‚³
        /// </summary>
        private static readonly int WaveSpeed = Shader.PropertyToID("_WaveSpeed");
        /// <summary>
        /// ”g‚Ì‘¬‚³
        /// </summary>
        private float _waveSpeed = 0.0f;

        /// <summary>
        /// Shader‚É’l‚ğ“n‚·@”g‚Ì‚‚³
        /// </summary>
        private static readonly int WaveHeight = Shader.PropertyToID("_WaveHeight");
        /// <summary>
        /// ”g‚Ì‚‚³
        /// </summary>
        private float _waveHeight = 0.0f;

        /// <summary>
        /// Shader‚É’l‚ğ“n‚·@‰Ÿ‚µo‚µ‹ï‡
        /// </summary>
        private static readonly int WaveSteepness = Shader.PropertyToID("_WaveSteepness");
        /// <summary>
        /// ‰Ÿ‚µo‚µ‹ï‡
        /// </summary>
        private float _waveSteepness = 0.0f;

        /// <summary>
        /// Shader‚É’l‚ğ“n‚·@”g‚Ì×‚©‚³
        /// </summary>
        private static readonly int WaveFrequency = Shader.PropertyToID("_WaveFrequency");
        /// <summary>
        /// ”g‚Ì×‚©‚³
        /// </summary>
        private float _waveFrequency = 0.25f;

        /// <summary>
        /// ŠC‚ÌXV
        /// </summary>
        /// <param name="dir">”g‚Ì•ûŒü</param>
        /// <param name="speed">”g‚Ì‘¬“x</param>
        /// <param name="height">”g‚Ì‚‚³</param>
        /// <param name="steep">”g‚Ì‰Ÿ‚µo‚µ‹ï‡</param>
        /// <param name="freq">”g‚Ì×‚©‚³</param>
        public void Ocean(Vector2 dir, float speed, float height, float steep, float freq)
        {
            if(_waveDirection != dir)
            {
                _waveDirection = dir;
                Shader.SetGlobalVector(WaveDir, _waveDirection);
            }
            if(_waveSpeed != speed)
            {
                _waveSpeed = speed;
                Shader.SetGlobalFloat (WaveSpeed, _waveSpeed);
            }
            if (_waveHeight != height)
            {
                _waveHeight = height;
                Shader.SetGlobalFloat(WaveHeight, _waveHeight);
            }
            if(_waveSteepness != steep)
            {
                _waveSteepness = steep;
                Shader.SetGlobalFloat(WaveSteepness, _waveSteepness);
            }
            if(_waveFrequency != freq)
            {
                _waveFrequency = freq;
                Shader.SetGlobalFloat(WaveFrequency, _waveFrequency);
            }
        }
    }
}