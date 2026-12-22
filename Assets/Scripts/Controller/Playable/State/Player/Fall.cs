using UnityEngine;

namespace Playable.Player
{
    /// <summary>
    /// Player落下
    /// </summary>
    public class Fall : PlayerStateBace
    {
        public Fall(PlayerController controller) : base(controller) { }

        public override void Start()
        {
            _controller.Action.MyAnimator.SetBool("Fall", true);
        }

        public override void Update()
        {
            //攻撃入力検知
            if (_controller.NextAction(out _))
            {
                return;
            }

            //移動
            var moveValue = SInputSystem.Instance.MoveValue;
            if (moveValue != Vector2.zero)
            {
                var forward = _controller.CameraForward();
                forward = (forward * moveValue.y + _controller.CameraTrans.right * moveValue.x) * _controller.CharData.AirSpeed;
                _controller.MoveVector.x = forward.x;
                _controller.MoveVector.z = forward.z;
            }

            //下降量の計算
            _controller.MoveVector.y += _controller.CharData.GravityValue * _controller.ElapsedTime();
            //落下速度の調節
            if (_controller.MoveVector.y < _controller.CharData.MaxFallSpeed)
                _controller.MoveVector.y = _controller.CharData.MaxFallSpeed;

            //移動と回転
            _controller.MoveAndRotate(_controller.MoveVector);

            var moveSpeed = new Vector3(_controller.Controller.velocity.x, 0, _controller.Controller.velocity.z).magnitude;
            _controller.Action.MyAnimator.SetFloat("MoveVelocity", moveSpeed);

            //着地判定
            if (_controller.Controller.isGrounded)
            {
                _controller.ChangeState(moveSpeed == 0 ? _controller.Idle : _controller.Move);
            }
        }

        public override void End()
        {
            _controller.Action.MyAnimator.SetBool("Fall", false);
        }
    }
}

