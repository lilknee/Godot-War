using UnityEngine;

/// <summary>
/// 士兵大脑：有限状态机 + 感知 + 掩体决策。
/// 对应 Godot 项目的 soldier_brain.gd（_tick_brain / _think_* 分发）。
/// </summary>
public class SoldierBrain : MonoBehaviour
{
    public enum State
    {
        Advance,
        MoveToCover,
        InCover,
        Withdraw,
        Dead
    }

    const float ViewRange = 45f;
    const float ThinkInterval = 0.25f;

    public Soldier Body { get; private set; }
    public Squad Squad { get; private set; }
    public State CurrentState { get; private set; }

    Soldier enemy;
    CoverPoint cover;
    Vector3 orderTarget;
    bool hasOrder;
    bool holdOrder;
    bool suppressOrder;
    float thinkTimer;
    float peekClock;
    bool peeking;

    public void Init(Soldier body, Squad squad)
    {
        Body = body;
        Squad = squad;
        body.Brain = this;
        CurrentState = State.Advance;
    }

    public void OrderMoveTo(Vector3 target)
    {
        hasOrder = true;
        holdOrder = false;
        suppressOrder = false;
        orderTarget = target;
        CoverSystem.Release(this);
        cover = null;
        CurrentState = State.Advance;
        if (Body != null && !Body.Dead)
        {
            Body.SetDestination(target);
        }
    }

    public void HoldPosition()
    {
        hasOrder = true;
        holdOrder = true;
        suppressOrder = false;
        if (Body != null)
        {
            Body.Halt();
            EnsureCover(ThreatPoint(), 20f);
            if (cover != null)
            {
                CurrentState = State.MoveToCover;
                Body.SetDestination(cover.StandPosition);
            }
            else
            {
                CurrentState = State.InCover;
            }
        }
    }

    public void SuppressFire()
    {
        hasOrder = true;
        holdOrder = true;
        suppressOrder = true;
        if (Body != null)
        {
            Body.Halt();
        }
    }

    void Update()
    {
        if (Body == null || Body.Dead)
        {
            CurrentState = State.Dead;
            return;
        }

        float dt = Time.deltaTime;
        thinkTimer -= dt;
        if (thinkTimer <= 0f)
        {
            thinkTimer = ThinkInterval;
            Think();
        }

        Act(dt);
    }

    void Think()
    {
        Soldier seen = ScanForEnemy();
        if (seen != null)
        {
            enemy = seen;
            if (Squad != null)
            {
                Squad.ReportContact(seen, this);
            }
        }
        else if (enemy != null && (enemy.Dead || Vector3.Distance(Body.Position, enemy.Position) > 70f))
        {
            enemy = null;
        }

        if (holdOrder || suppressOrder)
        {
            EnsureCover(ThreatPoint(), 18f);
            if (cover != null && cover.ReservedBy == this &&
                Vector3.Distance(Body.Position, cover.StandPosition) > 1.0f)
            {
                EnterMoveToCover();
            }
            else
            {
                CurrentState = State.InCover;
            }
            return;
        }

        if (hasOrder)
        {
            CurrentState = State.Advance;
            return;
        }

        // 没有命令时自主行动。
        if (enemy != null)
        {
            EnsureCover(enemy.Position, 16f);
            if (cover != null && cover.ReservedBy == this &&
                Vector3.Distance(Body.Position, cover.StandPosition) > 1.0f)
            {
                EnterMoveToCover();
            }
            else
            {
                CurrentState = State.InCover;
            }
            return;
        }

        if (Body.Hp < 30f && Squad != null)
        {
            if (CurrentState != State.Withdraw)
            {
                Body.SetDestination(Squad.RetreatPoint);
                CurrentState = State.Withdraw;
            }
            return;
        }

        EnsureCover(ThreatPoint(), 20f);
        if (cover != null && cover.ReservedBy == this &&
            Vector3.Distance(Body.Position, cover.StandPosition) > 1.0f)
        {
            EnterMoveToCover();
        }
        else
        {
            Body.Halt();
            CurrentState = State.InCover;
        }
    }

    void Act(float dt)
    {
        switch (CurrentState)
        {
            case State.Advance:
                ActAdvance();
                break;
            case State.MoveToCover:
                ActMoveToCover();
                break;
            case State.InCover:
                ActDefend(dt);
                break;
            case State.Withdraw:
                ActWithdraw();
                break;
        }
    }

    void ActAdvance()
    {
        Body.Aiming = false;

        if (enemy != null && CanSeeFromStanding(enemy))
        {
            if (cover == null || cover.ReservedBy != this)
            {
                CoverPoint found = CoverSystem.FindCover(Body.Position, enemy.Position, 12f, this);
                if (found != null)
                {
                    cover = found;
                    EnterMoveToCover();
                    return;
                }
            }

            Body.Halt();
            Body.Aiming = true;
            Body.SetCrouch(false);
            Body.SetFacing(enemy.Position - Body.Position);
            Body.TryFire(enemy);
            return;
        }

        if (hasOrder && !holdOrder && !Body.HasPath)
        {
            // 到达命令点后转为就地防守。
            holdOrder = true;
            CurrentState = State.InCover;
        }
    }

    void ActMoveToCover()
    {
        Body.Aiming = false;
        Body.SetCrouch(false);

        if (cover == null || cover.ReservedBy != this)
        {
            CurrentState = State.Advance;
            return;
        }

        float distance = Vector3.Distance(Body.Position, cover.StandPosition);
        if (distance < 1.0f)
        {
            Body.Halt();
            CurrentState = State.InCover;
            peeking = false;
            peekClock = Random.Range(0.3f, 1.2f);
        }
        else if (!Body.HasPath)
        {
            // 路径不可达，放弃这个掩体。
            CoverSystem.Release(this);
            cover = null;
            CurrentState = State.Advance;
        }
    }

    void ActDefend(float dt)
    {
        Body.Halt();

        if (enemy == null)
        {
            Body.SetCrouch(true);
            if (cover != null)
            {
                Body.SetFacing(-cover.Facing);
            }
            return;
        }

        Body.Aiming = true;
        Body.SetFacing(enemy.Position - Body.Position);

        if (!CanSeeFromStanding(enemy))
        {
            Body.SetCrouch(true);
            peeking = false;
            peekClock = 0.5f;
            return;
        }

        peekClock -= dt;
        if (peekClock <= 0f)
        {
            peeking = !peeking;
            peekClock = peeking ? Random.Range(1.0f, 1.7f) : Random.Range(1.2f, 2.2f);
        }

        Body.SetCrouch(!peeking);
        if (peeking)
        {
            Body.TryFire(enemy);
        }
    }

    void ActWithdraw()
    {
        Body.Aiming = false;
        Body.SetCrouch(false);
        if (!Body.HasPath)
        {
            hasOrder = true;
            holdOrder = true;
            CurrentState = State.InCover;
        }
    }

    void EnterMoveToCover()
    {
        CurrentState = State.MoveToCover;
        if (cover != null)
        {
            Body.SetDestination(cover.StandPosition);
        }
    }

    void EnsureCover(Vector3 threat, float radius)
    {
        if (cover != null && cover.ReservedBy == this)
        {
            return;
        }
        cover = CoverSystem.FindCover(Body.Position, threat, radius, this);
    }

    Soldier ScanForEnemy()
    {
        Soldier best = null;
        float bestDistance = ViewRange;
        var all = DemoBootstrap.AllSoldiers;
        for (int i = 0; i < all.Count; i++)
        {
            Soldier other = all[i];
            if (other == null || other == Body || other.Dead || other.Team == Body.Team)
            {
                continue;
            }
            float distance = Vector3.Distance(Body.Position, other.Position);
            if (distance >= bestDistance)
            {
                continue;
            }
            if (Physics.Linecast(Body.Eye, other.Eye, DemoBootstrap.ObstacleMask, QueryTriggerInteraction.Ignore))
            {
                continue;
            }
            bestDistance = distance;
            best = other;
        }
        return best;
    }

    /// <summary>用站立眼位判断能否探头射击（蹲下时眼位会被墙挡住）。</summary>
    bool CanSeeFromStanding(Soldier other)
    {
        if (other == null || other.Dead)
        {
            return false;
        }
        Vector3 from = Body.Position + Vector3.up * 1.6f;
        Vector3 to = other.Position + Vector3.up * other.EyeHeight;
        return !Physics.Linecast(from, to, DemoBootstrap.ObstacleMask, QueryTriggerInteraction.Ignore);
    }

    Vector3 ThreatPoint()
    {
        if (enemy != null)
        {
            return enemy.Position;
        }
        if (Squad != null)
        {
            return Squad.EnemyHome;
        }
        return Body.Position + Body.transform.forward * 20f;
    }

    public void OnBodyDied()
    {
        CurrentState = State.Dead;
        CoverSystem.Release(this);
        if (Squad != null)
        {
            Squad.NotifyCasualty(this);
        }
    }
}
