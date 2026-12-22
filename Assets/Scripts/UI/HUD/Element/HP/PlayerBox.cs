namespace UI.HUD
{
    /// <summary>
    /// PlayerのHPを表示する箱
    /// </summary>
    public class PlayerBox : HpBox
    {
        private void OnEnable()
        {
            if (!HUDManager.Instance)
            {
                return;
            }
            HUDManager.Instance.HpManager.CharacterChangeAction += CharacterChange;
            HUDManager.Instance.HpManager.MaxValueAction += ChangeMaxHp;
            HUDManager.Instance.HpManager.ValueAction += ChangeHp;
        }

        private void Start()
        {
            OnEnable();
        }

        private void OnDisable()
        {
            HUDManager.Instance.HpManager.CharacterChangeAction = null;
            HUDManager.Instance.HpManager.MaxValueAction = null;
            HUDManager.Instance.HpManager.ValueAction = null;
        }

    }
}