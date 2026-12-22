using UnityEngine;
using UnityEngine.UI;

namespace UI.HUD.HP
{
    [RequireComponent(typeof(Text))]
    public class Name : MonoBehaviour
    {
        Text _name;

        private void OnValidate()
        {
            _name = GetComponent<Text>();
        }

        public void SetName(string name)
        {
            _name.text = name;
        }
    }
}