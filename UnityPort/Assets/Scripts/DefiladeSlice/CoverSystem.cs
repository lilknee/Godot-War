using UnityEngine;

/// <summary>
/// 掩体检索：从士兵位置附近找一个"能挡住威胁方视线"的点。
/// 对应 Godot 里的 CoverSystem / CoverPoint 分配逻辑。
/// </summary>
public static class CoverSystem
{
    /// <summary>
    /// 为 asker 找一个掩体点。
    /// threat 是威胁来源（敌人位置）；没有敌人时传敌方基地。
    /// </summary>
    public static CoverPoint FindCover(Vector3 from, Vector3 threat, float maxDistance, SoldierBrain asker)
    {
        CoverPoint best = null;
        float bestScore = float.MaxValue;
        Vector3 threatEye = threat + Vector3.up * 1.6f;

        for (int i = 0; i < CoverPoint.All.Count; i++)
        {
            CoverPoint cp = CoverPoint.All[i];
            if (cp == null)
            {
                continue;
            }
            if (cp.Reserved && cp.ReservedBy != null && cp.ReservedBy != asker)
            {
                continue;
            }

            float distance = Vector3.Distance(from, cp.StandPosition);
            if (distance > maxDistance)
            {
                continue;
            }

            // 敌人看向"蹲下眼位"的视线必须被墙挡住，才算有效掩体。
            if (!Physics.Linecast(threatEye, cp.EyeCrouch, DemoBootstrap.ObstacleMask, QueryTriggerInteraction.Ignore))
            {
                continue;
            }

            // 离敌人太近的掩体没有意义。
            float threatDistance = Vector3.Distance(threat, cp.StandPosition);
            if (threatDistance < 5f)
            {
                continue;
            }

            // 优先近的掩体，同时让交火距离保持在大约 14 米。
            float score = distance + Mathf.Abs(threatDistance - 14f) * 0.5f;
            if (score < bestScore)
            {
                bestScore = score;
                best = cp;
            }
        }

        if (best != null)
        {
            best.Reserved = true;
            best.ReservedBy = asker;
        }
        return best;
    }

    public static void Release(SoldierBrain owner)
    {
        for (int i = 0; i < CoverPoint.All.Count; i++)
        {
            CoverPoint cp = CoverPoint.All[i];
            if (cp != null && cp.ReservedBy == owner)
            {
                cp.Reserved = false;
                cp.ReservedBy = null;
            }
        }
    }

    public static void ResetAll()
    {
        for (int i = 0; i < CoverPoint.All.Count; i++)
        {
            CoverPoint cp = CoverPoint.All[i];
            if (cp != null)
            {
                cp.Reserved = false;
                cp.ReservedBy = null;
            }
        }
    }
}
