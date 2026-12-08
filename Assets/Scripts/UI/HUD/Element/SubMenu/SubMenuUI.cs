using UnityEngine;
using UnityEngine.UI;

namespace UI.HUD
{
    /// <summary>
    /// サブウィンドウのUIマネージャー(右側のやつ)
    /// </summary>
    [RequireComponent(typeof(ScrollRect))]
    public class SubMenuUI : MonoBehaviour
    {
        [SerializeField, HideInInspector] private ScrollRect _scrollRect;

        private void OnValidate()
        {
            _scrollRect = GetComponent<ScrollRect>();
        }

        void Start()
        {
            gameObject.SetActive(false);
        }

    }
}