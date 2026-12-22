using UnityEngine;

namespace Interface
{
    /// <summary>
    /// ダメージを受けるためのインターフェース
    /// </summary>
    public interface IDamage
    {
        /// <summary>
        /// ダメージを受けるための関数
        /// </summary>
        /// <param name="damage">与えるダメージ</param>
        /// <param name="animeMag">アニメーションの再生速度</param>
        /// <param name="stopTime">ヒットストップの時間</param>
        /// <param name="force">力の方向</param>
        void Damage(int damage, float animeMag, float stopTime, Transform force);

        /// <summary>
        /// ダメージ + 吹き飛ばすための関数
        /// </summary>
        /// <param name="damage">与えるダメージ</param>
        /// <param name="force">力の方向</param>
        void BlowAway(float damage, Vector3 force);
    }
}