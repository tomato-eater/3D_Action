using UnityEngine;
using UnityEngine.UIElements;

public class CameraController : MonoBehaviour
{

    [Header("Parameter")]
    [SerializeField, Tooltip("透けさせたくないレイヤー")] LayerMask _layerMask;
    [SerializeField, Tooltip("カメラ速度 x_横軸 y_縦軸")] Vector2 _moveSpeed = new(15.0f, 15.0f);
    [SerializeField, Tooltip("高さの稼働範囲 x_低さ y_高さ")] Vector2 _limitArea = new Vector2(-75, 80);
    [SerializeField, Tooltip("カメラをずらす割合 低い方"), Range(0.0f, 1.0f)] float _minDodge = 0.1f;
    [SerializeField, Tooltip("カメラをずらす割合 高い方"), Range(0.0f, 1.0f)] float _maxDodge = 0.65f;

    [SerializeField, Tooltip("カメラの距離"), Min(0)] float _distance = 3.0f;
    [SerializeField, Tooltip("注目点の高さ")] float _height = 1.8f;



    [Header("Refer"), Tooltip("プレイヤーコントローラー")]
    [SerializeField] Playable.Player.PlayerController player;




    float yaw;  //横軸
    float pitch;//縦軸

    float currentTargetY = 0.0f;   //現在の注目点の高さ ジャンプなどによる上下をなだらかに
    float moveVelocityY = 0.0f;    //高さ調節中の速度保管用

    float currentDistance = 0.0f;   //カメラの距離

    // Start is called once before the first execution of Update after the MonoBehaviour is created
    void Start()
    {

        if (!player)
        {
            Debug.LogError("カメラで未割当有り");
        }

        yaw = transform.eulerAngles.y;
        pitch = transform.eulerAngles.x;
        if (pitch > 180)
        {
            pitch -= 360.0f;
        }

        currentDistance = _distance;
    }

    float tetes;

    // Update is called once per frame
    void LateUpdate()
    {
        Vector3 pos = Vector3.zero;
        Quaternion rot = Quaternion.identity;

        NormalMode(ref pos, ref rot);

        transform.SetPositionAndRotation(pos, rot);
    }

    /// <summary>
    /// 透け防止
    /// </summary>
    /// <param name="player">始点</param>
    /// <param name="dir">終点</param>
    /// <returns>最終的なカメラの距離</returns>
    float AntiSeeThrough(Vector3 player, Vector3 dir, float maxDis)
    {
        float cameraSize = 0.325f;

        if (Physics.SphereCast(player, cameraSize * 0.5f, dir.normalized, out var hit, maxDis, _layerMask))
        {
            return hit.distance;
        }
        return _distance;
    }


    void NormalMode(ref Vector3 pos , ref Quaternion rot)
    {
        //カメラの回転
        var moveVelocity = SInputSystem.Instance.CameraMove;
        yaw += moveVelocity.x * _moveSpeed.x * player.ElapsedTime();
        pitch += moveVelocity.y * _moveSpeed.y * player.ElapsedTime();
        //値の補正
        yaw = (yaw % 360.0f + 360.0f) % 360.0f;
        pitch = Mathf.Clamp(pitch, _limitArea.x, _limitArea.y);


        //高さの割合を求める
        float yRatio = Mathf.InverseLerp(_limitArea.x, _limitArea.y, pitch);

        //カメラの向き
        rot = Quaternion.Euler(pitch, yaw, 0);

        //注目位置
        Vector3 playerPos = player.transform.position;

        //視点に応じてアイレベルを変える
        float height = _height * (yRatio <= 0.1f ? 1.15f : yRatio > _maxDodge ? 2.0f : yRatio >= 0.5f && yRatio <= _maxDodge ? 1.25f : 1.0f);
        currentTargetY = Mathf.SmoothDamp(currentTargetY, playerPos.y + height, ref moveVelocityY, 0.6f);

        Vector3 target = new Vector3(playerPos.x, currentTargetY, playerPos.z);

        //横にカメラをずらす
        float right = 1 - Mathf.InverseLerp(_minDodge, _maxDodge, yRatio);
        //カメラの仮の位置
        pos = target + (rot * new Vector3(0, 0, -_distance)) + (rot * Vector3.right) * right * 1.25f;
        //カメラとの距離
        Vector3 targetToCamera = pos - target;

        //カメラ位置(距離)調節　
        float targetDistance = AntiSeeThrough(target, targetToCamera.normalized, targetToCamera.magnitude);
        float smoothSpeed = (targetDistance != currentDistance && targetDistance < currentDistance) ? 25.0f : 5.0f;
        currentDistance = Mathf.Lerp(currentDistance, targetDistance, smoothSpeed * Time.deltaTime);
        //最終結果
        pos = target + targetToCamera.normalized * currentDistance;
    }

}
