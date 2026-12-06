using System.Collections.Generic;
using UnityEngine;

/// <summary>
/// 掩体点：士兵在掩体后站立的位置。
/// 对应 Godot 里的 CoverPoint 资源。
/// </summary>
public class CoverPoint : MonoBehaviour
{
    public static readonly List<CoverPoint> All = new List<CoverPoint>();

    /// <summary>掩体朝向：从墙指向开阔地，也就是士兵背后的方向。</summary>
    public Vector3 Facing = Vector3.forward;

    public bool Reserved;
    public SoldierBrain ReservedBy;

    public Vector3 StandPosition
    {
        get { return transform.position; }
    }

    /// <summary>站立眼位，用于判断能否探头射击。</summary>
    public Vector3 EyeStand
    {
        get { return transform.position + Vector3.up * 1.6f; }
    }

    /// <summary>蹲下眼位，用于判断掩体是否真的挡视线。</summary>
    public Vector3 EyeCrouch
    {
        get { return transform.position + Vector3.up * 0.9f; }
    }

    void OnEnable()
    {
        if (!All.Contains(this))
        {
            All.Add(this);
        }
    }

    void OnDisable()
    {
        All.Remove(this);
    }
}
