using UnityEngine;
using UnityEngine.InputSystem.XR;

namespace Playable.Player
{
    /// <summary>
    /// PlayerのHPがなくなったらここ
    /// </summary>
    public class Dead : PlayerStateBace
    {
        float timer = 0;


        public Dead(PlayerController controller) : base(controller) { }

        public override void Start()
        {
            _controller.Action.MyAnimator.Play("Down");
            _controller.Controller.detectCollisions = false;
            timer = 0;
        }

        public override void Update()
        {
            timer += Time.deltaTime;

            if(timer >= 3)
            {
#if UNITY_EDITOR
                UnityEditor.EditorApplication.isPlaying = false;//ゲーム開発中
#else
                Application.Quit();//ゲーム開発後
#endif
            }
        }

        public override void End()
        {
            _controller.Controller.detectCollisions = true;
        }
    }
}