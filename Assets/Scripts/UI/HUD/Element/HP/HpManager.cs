using System;

namespace UI.HUD
{
    /// <summary>
    /// HP表示用のマネージャー
    /// </summary>
    public class HpManager
    {
        /// <summary>
        /// 名前の更新
        /// </summary>
        public Action<string, int, int> CharacterChangeAction;
        /// <summary>
        /// Hp最大値の更新
        /// </summary>
        public Action<int> MaxValueAction;
        /// <summary>
        /// Hp数値の更新
        /// </summary>
        public Action<int> ValueAction;


        /// <summary>
        /// 名前、HP、最大HP　を変更
        /// </summary>
        /// <param name="name">名前</param>
        /// <param name="maxValue">最大値</param>
        /// <param name="value">現在地</param>
        public void ChangeCharacter(string name, int maxValue, int value)
        {
            CharacterChangeAction?.Invoke(name, maxValue, value);
        }

        public void ChangeMaxHp(int maxValue)
        {
            MaxValueAction?.Invoke(maxValue);
        }

        public void ChangeHp(int value)
        {
            ValueAction?.Invoke(value);
        }
    }
}