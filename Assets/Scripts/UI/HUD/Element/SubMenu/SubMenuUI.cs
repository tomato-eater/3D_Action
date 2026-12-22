using UnityEngine;
using UnityEngine.EventSystems;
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
            //有効・無効を切り替える為、ここに記述
            HUDManager.Instance.SubMenuManager.ActiveEvent += ActiveChanger;

            gameObject.SetActive(false);
        }

        private void OnEnable()
        {
            EventSystem.current.SetSelectedGameObject(_scrollRect.content.GetChild(0).gameObject);
        }

        private void OnDestroy()
        {
            //有効・無効を切り替える為、ここに記述]
            if (HUDManager.Instance)
            {
                HUDManager.Instance.SubMenuManager.ActiveEvent += ActiveChanger;
            }
        }

        private void ActiveChanger(bool active)
        {
            gameObject.SetActive(active);
        }
    }
}