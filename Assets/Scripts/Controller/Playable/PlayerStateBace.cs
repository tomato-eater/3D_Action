using ControllerBace;

namespace Playable.Player
{
    /// <summary>
    /// PlayerのStateBase
    /// </summary>
    public abstract class PlayerStateBace : StateBase<PlayerController>
    {
        protected PlayerStateBace(PlayerController controller) : base(controller) { }
    }
}