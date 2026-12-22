using System;

namespace UI.HUD
{
    /// <summary>
    /// サブメニュー管理用のマネージャー
    /// </summary>
    public class SubMenuManager
    {
        /// <summary>
        /// 有効状態切り替えイベント
        /// </summary>
        public Action<bool> ActiveEvent;

        /// <summary>
        /// 有効状態切り替え
        /// </summary>
        /// <param name="active">Active状態</param>
        public void ActiveChanger(bool active)
        {
            ActiveEvent?.Invoke(active);
        }

    }
}