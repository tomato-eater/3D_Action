using UnityEngine;

namespace Playable.Player
{
    /// <summary>
    /// Playerロックオン管理
    /// </summary>
    public class TargetController : MonoBehaviour
    {
        [Header("Parameter")]
        [SerializeField] float scoutingRadius;
        [SerializeField] float angle;
        [SerializeField] LayerMask mask;

        [Header("Component")]
        PlayerController _player;

        BattleArea battleArea;
        int individual;
        int part;

        /// <summary>
        /// 索敵時にヒットしたコライダー
        /// </summary>
        Collider[] _hit = new Collider[10];

        private void OnValidate()
        {
            _player = GetComponent<PlayerController>();
        }

        void Update()
        {
            //ターゲットロックオン・オフ
            LockEnemy();
            //ターゲット変更
            if (_player.target)
            {
                if (Vector3.Distance(transform.position, _player.target.transform.position) > scoutingRadius)
                {
                    _player.target = null;
                    battleArea = null;
                    return;
                }

                ChangeEnemy();
            }
        }



        /// <summary>
        /// 敵のロックオン、オフ
        /// </summary>
        void LockEnemy()
        {
            if (SInputSystem.Instance.TargetTrigger)
            {
                //既にターゲットがいる
                if (_player.target != null)
                {
                    _player.target = null;
                    battleArea = null;
                    return;
                }
                //ターゲットがいない
                //敵の取得
                if (GetShortestCollider(out var collider))
                {
                    if (collider == null) return;

                    //最短にいる敵を取得
                    if (collider.transform.TryGetComponent<Enemy.EnemyController>(out var controller))
                    {
                        //ロックオン
                        part = 0;
                        _player.target = controller.points[part];
                        //グループを取得
                        if (collider.transform.parent.TryGetComponent<BattleArea>(out battleArea))
                        {
                            //ロックオンした奴は何番目か
                            for (individual = 0; individual < battleArea.enemyControllers.Length; individual++)
                            {
                                //発見次第終了
                                if (controller == battleArea.enemyControllers[individual])
                                    break;
                            }
                        }
                    }
                }
            }
        }

        /// <summary>
        /// 索敵後、範囲内で最も近い敵を取得
        /// </summary>
        /// <param name="collider">最も近いコライダーが入る</param>
        /// <returns>取得できたか ? true : false</returns>
        bool GetShortestCollider(out Collider collider)
        {
            collider = null;
            float minDir = float.MaxValue;

            //範囲内で索敵
            Physics.OverlapSphereNonAlloc(_player.transform.position, scoutingRadius, _hit, mask);
            //該当した敵を洗い出す
            foreach (var enemy in _hit)
            {
                if (enemy == null) continue;
                //自身から敵へのベクトル、角度を調べる
                var cameraPos = _player.CameraTrans.position;
                cameraPos.y = _player.transform.position.y;
                var dir = (enemy.transform.position - cameraPos).normalized;
                var eAngle = Vector3.Angle(_player.CameraForward(), dir);
                //範囲内なら
                if (eAngle < angle * 0.5f)
                {
                    //距離を計算　最短を選択
                    var toDir = (enemy.transform.position - _player.transform.position).sqrMagnitude;
                    if (toDir < minDir)
                    {
                        minDir = toDir;
                        collider = enemy;
                    }
                }
            }
            return true;
        }



        /// <summary>
        /// ターゲットの変更
        /// </summary>
        void ChangeEnemy()
        {
            //敵を変える
            if (SInputSystem.Instance.ChangeTriggerT)
            {
                ChangeTarget();
            }

            //部位を変える
            if (SInputSystem.Instance.ChangeTriggerP)
            {
                //部位が１つの場合は敵自体を変える
                if (battleArea.enemyControllers[individual].points.Length == 1)
                {
                    ChangeTarget();
                }
                else
                {
                    ChangePoint();
                }
            }
        }

        /// <summary>
        /// 標的の変更
        /// </summary>
        void ChangeTarget()
        {
            individual++;
            if (individual >= battleArea.enemyControllers.Length)
            {
                individual = 0;
            }
            part = 0;

            ChangeLock();
        }
        /// <summary>
        /// 部位の変更
        /// </summary>
        void ChangePoint()
        {
            part++;
            if (part >= battleArea.enemyControllers[individual].points.Length)
            {
                part = 0;
            }
            ChangeLock();
        }
        /// <summary>
        /// 変更を更新
        /// </summary>
        private void ChangeLock()
        {
            _player.target = battleArea.enemyControllers[individual].points[part];
        }


        /// <summary>
        /// 索敵範囲の可視化
        /// </summary>
        void OnDrawGizmosSelected()
        {
            Gizmos.color = Color.green;
            Gizmos.DrawWireSphere(transform.position, scoutingRadius);

            Vector3 leftBoundary = Quaternion.Euler(0, -angle * 0.5f, 0) * _player.CameraForward();
            Vector3 rightBoundary = Quaternion.Euler(0, angle * 0.5f, 0) * _player.CameraForward();

            var pos = _player.CameraTrans.position;
            pos.y = _player.transform.position.y;

            Gizmos.DrawLine(pos, pos + leftBoundary * angle);
            Gizmos.DrawLine(pos, pos + rightBoundary * angle);
        }
    }
}