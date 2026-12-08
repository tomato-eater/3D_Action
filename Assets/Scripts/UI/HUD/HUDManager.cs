using UnityEngine;

namespace UI.HUD
{
    /// <summary>
    /// ヘッドアップディスプレイマネージャー
    /// </summary>
    public class HUDManager : MonoBehaviour
    {
        /// <summary>
        /// ヘッドアップディスプレイのマネージャ
        /// </summary>
        public static HUDManager Instance { get; private set; }

        /// <summary>
        /// HPのマネージャー
        /// </summary>
        public HpManager HpManager { get; } = new();

        /// <summary>
        /// サブウィンドウのマネージャー(右側のやつ)
        /// </summary>
        public SubMenuManager SubMenuManager { get; } = new();

        private void Awake()
        {
            if(Instance != null && Instance != this)
            {
                Destroy(gameObject);
                return;
            }

            Instance = this;

        }

        private void OnDestroy()
        {
            Instance = null;
        }


    }
}