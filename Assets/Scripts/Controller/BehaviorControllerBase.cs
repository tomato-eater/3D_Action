using UnityEngine;

namespace ControllerBace
{
    /// <summary>
    /// コントローラーテンプレート
    /// </summary>
    public class BehaviorControllerBase<TController, TState> : MonoBehaviour where TState : StateBase<TController>
    {
        /// <summary>
        /// 現在のステート
        /// </summary>
        protected TState State { get; private set; }

        protected virtual void Update()
        {
            State?.Update();
        }

        /// <summary>
        /// ステートの切り替え
        /// </summary>
        /// <param name="s">切り替え先のステート</param>
        public void ChangeState(TState s)
        {
            State?.End();
            State = s;
            State?.Start();
        }
    }
}