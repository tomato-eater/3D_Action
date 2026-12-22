using ControllerBace;

namespace Enemy
{
    /// <summary>
    /// EnemyのStateBase
    /// </summary>
    public abstract class EnemyStateBace : StateBase<EnemyController>
    {
        protected EnemyStateBace(EnemyController controller) : base(controller) { }
    }
}