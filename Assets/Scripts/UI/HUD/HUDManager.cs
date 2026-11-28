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

        private void Awake()
        {
            if(Instance != null)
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