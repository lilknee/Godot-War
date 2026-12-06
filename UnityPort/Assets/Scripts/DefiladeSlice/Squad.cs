using System.Collections.Generic;
using UnityEngine;

/// <summary>
/// 小队：命令、编队位置分配、共享敌人情报。
/// 对应 Godot 项目的 squad.gd（Cmd 枚举 + _tick_squad）。
/// </summary>
public class Squad : MonoBehaviour
{
    public enum Cmd
    {
        None,
        Move,
        Hold,
        Suppress,
        FlankLeft,
        FlankRight,
        Assault,
        Capture,
        Withdraw
    }

    public Team Team;
    public Vector3 Home;
    public Vector3 EnemyHome;
    public Cmd Command { get; private set; }
    public Vector3 Objective { get; private set; }
    public Soldier LastKnownEnemy { get; private set; }
    public float LastContactTime { get; private set; }
    public readonly List<SoldierBrain> Members = new List<SoldierBrain>();

    public Vector3 RetreatPoint
    {
        get { return Home; }
    }

    void Start()
    {
        InvokeRepeating(nameof(TickSquad), 0.5f, 0.5f);
    }

    public void Issue(Cmd command, Vector3 target)
    {
        Command = command;
        Objective = target;

        Vector3 direction = target - Home;
        direction.y = 0f;
        if (direction.sqrMagnitude < 0.01f)
        {
            direction = Vector3.forward;
        }
        direction.Normalize();
        Vector3 right = Vector3.Cross(Vector3.up, direction);

        for (int i = 0; i < Members.Count; i++)
        {
            SoldierBrain brain = Members[i];
            if (brain == null || brain.Body == null || brain.Body.Dead)
            {
                continue;
            }

            switch (command)
            {
                case Cmd.Hold:
                    brain.HoldPosition();
                    break;
                case Cmd.Suppress:
                    brain.SuppressFire();
                    break;
                case Cmd.Withdraw:
                    brain.OrderMoveTo(Home);
                    break;
                case Cmd.FlankLeft:
                    brain.OrderMoveTo(target - right * 14f + right * SlotOffset(i));
                    break;
                case Cmd.FlankRight:
                    brain.OrderMoveTo(target + right * 14f + right * SlotOffset(i));
                    break;
                default:
                    brain.OrderMoveTo(target + right * SlotOffset(i) + direction * ((i % 2) * 1.5f));
                    break;
            }
        }
    }

    float SlotOffset(int index)
    {
        return (index - (Members.Count - 1) * 0.5f) * 2.4f;
    }

    public void ReportContact(Soldier enemy, SoldierBrain by)
    {
        if (enemy == null || enemy.Dead)
        {
            return;
        }
        LastKnownEnemy = enemy;
        LastContactTime = Time.time;
    }

    public void NotifyCasualty(SoldierBrain brain)
    {
        if (LastKnownEnemy != null && LastKnownEnemy.Dead)
        {
            LastKnownEnemy = null;
        }
    }

    public int AliveCount()
    {
        int count = 0;
        for (int i = 0; i < Members.Count; i++)
        {
            if (Members[i] != null && Members[i].Body != null && !Members[i].Body.Dead)
            {
                count++;
            }
        }
        return count;
    }

    void TickSquad()
    {
        // 情报过期后清空，避免士兵一直追着旧位置。
        if (LastKnownEnemy != null && Time.time - LastContactTime > 10f)
        {
            LastKnownEnemy = null;
        }
    }
}
