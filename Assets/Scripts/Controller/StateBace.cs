namespace ControllerBace
{
    /// <summary>
    /// ステートテンプレート
    /// </summary>
    public abstract class StateBase<TController>
    {
        /// <summary>
        /// コントローラー
        /// </summary>
        protected TController _controller;
        /// <summary>
        /// 宣言
        /// </summary>
        /// <param name="t">コントローラー</param>
        public StateBase(TController t) => _controller = t;

        /// <summary>
        /// 切り替え直後
        /// </summary>
        public virtual void Start() { }

        /// <summary>
        /// 更新
        /// </summary>
        public abstract void Update();

        /// <summary>
        /// 切り替え直前
        /// </summary>
        public virtual void End() { }
    }
}