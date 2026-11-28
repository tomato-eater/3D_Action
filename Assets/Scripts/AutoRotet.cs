using UnityEngine;

public class AutoRotet : MonoBehaviour
{
    [SerializeField] float speed;
    [SerializeField] bool x;
    [SerializeField] bool y;
    [SerializeField] bool z;

    // Update is called once per frame
    void Update()
    {
        if (x)
        {
            transform.Rotate(speed * Time.deltaTime, 0, 0);
        }

        if (y)
        {
            transform.Rotate(0, speed * Time.deltaTime, 0);
        }

        if (z)
        {
            transform.Rotate(0, 0, speed * Time.deltaTime);
        }

    }
}
