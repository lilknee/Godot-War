using System.Collections.Generic;
using UnityEngine;

/// <summary>
/// 士兵角色：CharacterController 移动 + 路径跟随 + 分离转向 + 姿态/射击。
/// 对应 Godot 项目的 soldier.gd（_advance_movement / _physics_tick）。
/// </summary>
[RequireComponent(typeof(CharacterController))]
public class Soldier : MonoBehaviour
{
    public const float WalkSpeed = 1.74f;
    public const float RunSpeed = 4.48f;
    public const float StrafeSpeed = 2.24f;
    public const float Accel = 13f;
    public const float TurnRate = 8f;

    public Team Team;
    public Squad Squad;
    public SoldierBrain Brain;

    public float Hp = 100f;
    public bool Dead;

    /// <summary>为 true 时大脑接管朝向（瞄准/探头），否则移动方向就是朝向。</summary>
    public bool Aiming;

    public float CrouchAmount { get; private set; }

    CharacterController controller;
    Transform visual;
    readonly List<Vector3> path = new List<Vector3>();
    int pathIndex;
    Vector3 planarVelocity;
    Vector3 desiredFacing = Vector3.forward;
    float verticalVelocity;
    float crouchTarget;
    float speedScale = 1f;
    float nextShotTime;

    public Vector3 Position
    {
        get { return transform.position; }
    }

    /// <summary>当前姿态下的眼位高度：站立 1.6 米，蹲下 0.9 米。</summary>
    public float EyeHeight
    {
        get { return Mathf.Lerp(1.6f, 0.9f, CrouchAmount); }
    }

    public Vector3 Eye
    {
        get { return transform.position + Vector3.up * EyeHeight; }
    }

    public bool HasPath
    {
        get { return pathIndex < path.Count; }
    }

    void Awake()
    {
        controller = GetComponent<CharacterController>();
    }

    public void Bind(Transform visualTransform)
    {
        visual = visualTransform;
    }

    public void SetCrouch(bool crouch)
    {
        crouchTarget = crouch ? 1f : 0f;
    }

    public void SetFacing(Vector3 direction)
    {
        direction.y = 0f;
        if (direction.sqrMagnitude > 0.0001f)
        {
            desiredFacing = direction.normalized;
        }
    }

    public void SetDestination(Vector3 destination)
    {
        path.Clear();
        pathIndex = 0;

        List<Vector3> found = DemoBootstrap.Map != null
            ? DemoBootstrap.Map.FindPath(transform.position, destination)
            : null;
        if (found != null && found.Count > 0)
        {
            path.AddRange(found);
        }
        else
        {
            path.Add(destination);
        }
    }

    public void Halt()
    {
        path.Clear();
        pathIndex = 0;
    }

    public void TakeDamage(float amount)
    {
        if (Dead)
        {
            return;
        }
        Hp -= amount;
        if (Hp < 30f)
        {
            speedScale = 0.65f;
        }
        if (Hp <= 0f)
        {
            Die();
        }
    }

    public void Die()
    {
        if (Dead)
        {
            return;
        }
        Dead = true;
        Hp = 0f;
        if (controller != null)
        {
            controller.enabled = false;
        }
        if (visual != null)
        {
            visual.localRotation = Quaternion.Euler(0f, 0f, 90f);
            visual.localPosition = new Vector3(0f, 0.35f, 0f);
        }
        if (Brain != null)
        {
            Brain.OnBodyDied();
        }
    }

    void Update()
    {
        if (Dead)
        {
            return;
        }

        float dt = Time.deltaTime;
        CrouchAmount = Mathf.MoveTowards(CrouchAmount, crouchTarget, 4.2f * dt);
        UpdateVisual();

        Vector3 targetVelocity = Vector3.zero;
        if (HasPath)
        {
            Vector3 waypoint = path[pathIndex];
            Vector3 to = waypoint - transform.position;
            to.y = 0f;
            if (to.magnitude <= 0.4f)
            {
                pathIndex++;
            }
            else
            {
                targetVelocity = to.normalized * CurrentSpeed();
            }
        }

        if (targetVelocity.sqrMagnitude > 0.001f)
        {
            targetVelocity += Separation() * 0.85f;
            if (targetVelocity.sqrMagnitude > 0.001f)
            {
                targetVelocity = targetVelocity.normalized * CurrentSpeed();
            }
        }

        planarVelocity = Vector3.MoveTowards(planarVelocity, targetVelocity, Accel * dt);

        if (controller.isGrounded && verticalVelocity < 0f)
        {
            verticalVelocity = -1f;
        }
        else
        {
            verticalVelocity -= 18f * dt;
        }
        controller.Move((planarVelocity + Vector3.up * verticalVelocity) * dt);

        if (!Aiming && planarVelocity.sqrMagnitude > 0.25f)
        {
            desiredFacing = planarVelocity.normalized;
        }
        Quaternion want = Quaternion.LookRotation(desiredFacing, Vector3.up);
        transform.rotation = Quaternion.RotateTowards(
            transform.rotation, want, TurnRate * Mathf.Rad2Deg * dt);
    }

    void UpdateVisual()
    {
        if (visual == null)
        {
            return;
        }
        float heightScale = 1f - 0.3f * CrouchAmount;
        visual.localScale = new Vector3(0.7f, heightScale, 0.7f);
        visual.localPosition = new Vector3(0f, heightScale, 0f);
    }

    float CurrentSpeed()
    {
        return RunSpeed * (1f - 0.55f * CrouchAmount) * speedScale;
    }

    Vector3 Separation()
    {
        Vector3 push = Vector3.zero;
        List<Soldier> all = DemoBootstrap.AllSoldiers;
        for (int i = 0; i < all.Count; i++)
        {
            Soldier other = all[i];
            if (other == null || other == this || other.Dead)
            {
                continue;
            }
            Vector3 delta = transform.position - other.transform.position;
            delta.y = 0f;
            float distance = delta.magnitude;
            if (distance > 0.01f && distance < 1.6f)
            {
                push += delta / distance * (1.6f - distance);
            }
        }
        return push;
    }

    /// <summary>尝试朝目标开一枪；返回是否真的开火。</summary>
    public bool TryFire(Soldier target)
    {
        if (Dead || target == null || target.Dead)
        {
            return false;
        }
        if (Time.time < nextShotTime)
        {
            return false;
        }
        nextShotTime = Time.time + 0.35f;

        Vector3 origin = transform.position + Vector3.up * (EyeHeight + 0.1f) + transform.forward * 0.5f;
        Vector3 aim = target.transform.position + Vector3.up * 1.0f;
        Vector3 direction = (aim - origin).normalized;
        direction = Quaternion.Euler(
            Random.Range(-2.5f, 2.5f),
            Random.Range(-2.5f, 2.5f),
            0f) * direction;

        Vector3 end = origin + direction * 60f;
        int mask = DemoBootstrap.ObstacleMask | DemoBootstrap.SoldierMask;
        RaycastHit hit;
        if (Physics.Raycast(origin, direction, out hit, 60f, mask, QueryTriggerInteraction.Ignore))
        {
            end = hit.point;
            Soldier other = hit.collider.GetComponentInParent<Soldier>();
            if (other != null && other != this && other.Team != Team)
            {
                other.TakeDamage(15f);
            }
        }

        DemoBootstrap.SpawnTracer(
            origin,
            end,
            Team == Team.Blue ? new Color(0.60f, 0.85f, 1f) : new Color(1f, 0.55f, 0.45f));
        return true;
    }
}
