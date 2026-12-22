namespace Interface
{
    /// <summary>
    /// 行動速度がTimeScaleに依存しない時がある
    /// </summary>
    public interface IElapsedTime
    {
        /// <summary>
        /// 行動取得取得
        /// </summary>
        /// <returns> 行動取得取得 </returns>
        float ElapsedTime();
    }
}