using UI.HUD.HP;
using UnityEngine;
using UnityEngine.UI;

namespace UI.HUD
{
    /// <summary>
    /// Hpの箱
    /// </summary>
    public class HpBox : MonoBehaviour
    {
        Name charaName;
        HpValue hpValue;

        Slider hpSlider;

        private void OnValidate()
        {
            charaName = GetComponentInChildren<Name>();
            hpValue = GetComponentInChildren<HpValue>();
            hpSlider = GetComponentInChildren<Slider>();
        }


        //名前、最大HP、現在HP　を変更
        protected void CharacterChange(string name, int maxValue, int value)
        {
            charaName.SetName(name);
            ChangeMaxHp(maxValue);
            ChangeHp(value);
        }
        //最大HPのみ変更
        protected void ChangeMaxHp(int maxValue)
        {
            hpSlider.maxValue = maxValue;
        }
        //現在HPのみ変更
        protected void ChangeHp(int value)
        {
            hpValue.UpdateValue(value);
            hpSlider.value = value;
        }
    }

}
