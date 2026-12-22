using UnityEngine;
using UnityEngine.UI;

namespace UI.HUD.HP
{
    [RequireComponent(typeof(Text))]
    public class HpValue : MonoBehaviour
    {
        Text _value;

        private void OnValidate()
        {
            _value = GetComponent<Text>();
        }

        /// <summary>
        /// Hp数値の更新
        /// </summary>
        /// <param name="value">更新後の値</param>
        public void UpdateValue(int value)
        {
            _value.text = value.ToString();
        }
    }
}