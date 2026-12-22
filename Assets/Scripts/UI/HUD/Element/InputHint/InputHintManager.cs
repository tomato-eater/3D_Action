using UnityEngine;

namespace UI.HUD
{
    /// <summary>
    /// 操作方法のヒント(仮)を管理するクラス
    /// </summary>
    public class InputHintManager : MonoBehaviour
    {
        /// <summary>
        /// ヒントのテキスト切り替え(仮)
        /// </summary>
        /// <param name="hint">通常なら true バトルなら false</param>
        public void ChangeHint(bool hint)
        {
            transform.GetChild(0).gameObject.SetActive(hint);
            transform.GetChild(1).gameObject.SetActive(!hint);
        }
    }
}