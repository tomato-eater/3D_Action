using System;

namespace UI.HUD
{
    /// <summary>
    /// HP表示用のマネージャー
    /// </summary>
    public class HpManager
    {
        /// <summary>
        /// 名前の更新イベント
        /// </summary>
        public Action<string, int, int> CharacterChangeAction;
        /// <summary>
        /// Hp最大値の更新イベント
        /// </summary>
        public Action<int> MaxValueAction;
        /// <summary>
        /// Hp数値の更新イベント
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

        /// <summary>
        /// 最大HPのみ変更
        /// </summary>
        /// <param name="maxValue">最大値</param>
        public void ChangeMaxHp(int maxValue)
        {
            MaxValueAction?.Invoke(maxValue);
        }

        /// <summary>
        /// 現在HPのみ変更
        /// </summary>
        /// <param name="value">現在HP</param>
        public void ChangeHp(int value)
        {
            ValueAction?.Invoke(value);
        }
    }
}