using UnityEngine;

public enum Team
{
    Blue,
    Red
}

public enum Stance
{
    Stand,
    Crouch
}

/// <summary>
/// 挂在墙体/箱子上，用于标记"会阻挡视线与寻路"的物体。
/// 对应 Godot 里的 world 物理层。
/// </summary>
public class Obstacle : MonoBehaviour
{
}
