namespace Interface
{
    /// <summary>
    /// HitStop時(HitSlowだけどね)のアニメーションの倍率と時間のインターフェース
    /// </summary>
    public interface IHitAni
    {
        /// <summary>
        /// HitStop時のアニメーションの倍率と時間
        /// </summaryHitStop時のアニメーションの倍率と時間</returns>
        (float speed, float time) HitAniMagTime();
    }
}