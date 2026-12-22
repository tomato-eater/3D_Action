using UnityEngine;

namespace Playable.Player
{
    /// <summary>
    /// Playerスキル
    /// </summary>
    public class Unique : PlayerStateBace
    {
        public Unique(PlayerController controller) : base(controller) { }

        public override void Start()
        {
            _controller.Action.UniqueStart();
        }

        public override void Update()
        {
            if (_controller.Action.UniqueUpdate(_controller.ElapsedTime()))
            {
                _controller.ChangeState(_controller.Idle);
                return;
            }
        }

        public override void End()
        {
            
        }

    }
}
