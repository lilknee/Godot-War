using System.Collections.Generic;
using UnityEngine;

/// <summary>
/// 自动搭建演示场景：地面、掩体、两个小队、相机和灯光。
/// 对应 Godot 项目里 game.gd 运行时生成世界的做法。
/// 打开工程后直接点 Play 即可。
/// </summary>
public class DemoBootstrap : MonoBehaviour
{
    public const int ObstacleLayer = 8;
    public const int SoldierLayer = 9;

    public static readonly int ObstacleMask = 1 << ObstacleLayer;
    public static readonly int SoldierMask = 1 << SoldierLayer;

    public static DemoBootstrap Instance;
    public static TacticalMap Map;
    public static readonly List<Soldier> AllSoldiers = new List<Soldier>();

    public static Squad BlueSquad;
    public static Squad RedSquad;

    public static readonly Vector3 BlueHome = new Vector3(-24f, 0f, -24f);
    public static readonly Vector3 RedHome = new Vector3(24f, 0f, 24f);
    public static readonly Vector3 ArenaCenter = Vector3.zero;

    [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.AfterSceneLoad)]
    static void AutoBoot()
    {
        if (Instance != null)
        {
            return;
        }
        GameObject root = new GameObject("DefiladeSlice");
        root.AddComponent<DemoBootstrap>();
    }

    void Awake()
    {
        Instance = this;
        AllSoldiers.Clear();
        CoverPoint.All.Clear();

        BuildEnvironment();
        BuildArena();
        Physics.SyncTransforms();
        Map = new TacticalMap(ArenaCenter, 64f, 1f);
        SpawnSquads();

        gameObject.AddComponent<DemoHud>();
    }

    void BuildEnvironment()
    {
        GameObject ground = GameObject.CreatePrimitive(PrimitiveType.Cube);
        ground.name = "Ground";
        ground.layer = 0;
        ground.transform.SetParent(transform, false);
        ground.transform.position = new Vector3(0f, -0.1f, 0f);
        ground.transform.localScale = new Vector3(64f, 0.2f, 64f);
        ground.GetComponent<Renderer>().sharedMaterial = Mat(new Color(0.20f, 0.24f, 0.19f));

        Camera camera = FindObjectOfType<Camera>();
        if (camera == null)
        {
            GameObject cameraGo = new GameObject("Main Camera");
            cameraGo.tag = "MainCamera";
            camera = cameraGo.AddComponent<Camera>();
            cameraGo.AddComponent<AudioListener>();
        }
        camera.transform.position = new Vector3(0f, 46f, -44f);
        camera.transform.LookAt(new Vector3(0f, 0f, 4f));
        camera.fieldOfView = 40f;
        camera.clearFlags = CameraClearFlags.SolidColor;
        camera.backgroundColor = new Color(0.05f, 0.06f, 0.07f);

        Light sun = FindObjectOfType<Light>();
        if (sun == null)
        {
            GameObject lightGo = new GameObject("Sun");
            sun = lightGo.AddComponent<Light>();
            sun.type = LightType.Directional;
        }
        sun.transform.rotation = Quaternion.Euler(50f, -30f, 0f);
        sun.intensity = 1.25f;
        sun.shadows = LightShadows.Soft;

        RenderSettings.ambientLight = new Color(0.35f, 0.37f, 0.40f);
    }

    void BuildArena()
    {
        // 低墙：可以蹲在后面，也能探头射击。
        Wall(new Vector3(-14f, 0.6f, -6f), new Vector3(4f, 1.2f, 1f), true);
        Wall(new Vector3(-8f, 0.6f, 4f), new Vector3(5f, 1.2f, 1f), true);
        Wall(new Vector3(-18f, 0.6f, 8f), new Vector3(3f, 1.2f, 1f), true);
        Wall(new Vector3(-6f, 0.6f, -12f), new Vector3(4f, 1.2f, 1f), true);
        Wall(new Vector3(-20f, 0.6f, -2f), new Vector3(1f, 1.2f, 3f), true);
        Wall(new Vector3(0f, 0.6f, 0f), new Vector3(4f, 1.2f, 4f), true);
        Wall(new Vector3(10f, 0.6f, 14f), new Vector3(4f, 1.2f, 1f), true);
        Wall(new Vector3(16f, 0.6f, 6f), new Vector3(1f, 1.2f, 3f), true);

        // 高墙：只阻挡视线和寻路，不能当掩体使用。
        Wall(new Vector3(-10f, 1.5f, -18f), new Vector3(6f, 3f, 0.6f), false);
        Wall(new Vector3(10f, 1.5f, 10f), new Vector3(6f, 3f, 0.6f), false);
        Wall(new Vector3(-6f, 1.5f, 14f), new Vector3(0.6f, 3f, 6f), false);
        Wall(new Vector3(14f, 1.5f, -10f), new Vector3(0.6f, 3f, 6f), false);
    }

    void Wall(Vector3 position, Vector3 size, bool isCover)
    {
        GameObject wall = GameObject.CreatePrimitive(PrimitiveType.Cube);
        wall.name = isCover ? "CoverWall" : "Blocker";
        wall.layer = ObstacleLayer;
        wall.transform.SetParent(transform, false);
        wall.transform.position = position;
        wall.transform.localScale = size;
        wall.GetComponent<Renderer>().sharedMaterial = Mat(
            isCover ? new Color(0.44f, 0.46f, 0.40f) : new Color(0.21f, 0.22f, 0.24f));
        wall.AddComponent<Obstacle>();

        if (isCover)
        {
            AddCoverPoints(position, size);
        }
    }

    void AddCoverPoints(Vector3 center, Vector3 size)
    {
        const float offset = 0.75f;
        float halfX = size.x * 0.5f;
        float halfZ = size.z * 0.5f;

        int zCount = Mathf.Max(1, Mathf.FloorToInt(size.z / 2.2f));
        for (int i = 0; i < zCount; i++)
        {
            float t = (i + 0.5f) / zCount;
            float z = Mathf.Lerp(-halfZ + 0.6f, halfZ - 0.6f, t);
            if (size.z < 1.2f)
            {
                z = 0f;
            }
            MakeCover(new Vector3(center.x + halfX + offset, 0f, center.z + z), Vector3.right);
            MakeCover(new Vector3(center.x - halfX - offset, 0f, center.z + z), Vector3.left);
        }

        int xCount = Mathf.Max(1, Mathf.FloorToInt(size.x / 2.2f));
        for (int i = 0; i < xCount; i++)
        {
            float t = (i + 0.5f) / xCount;
            float x = Mathf.Lerp(-halfX + 0.6f, halfX - 0.6f, t);
            if (size.x < 1.2f)
            {
                x = 0f;
            }
            MakeCover(new Vector3(center.x + x, 0f, center.z + halfZ + offset), Vector3.forward);
            MakeCover(new Vector3(center.x + x, 0f, center.z - halfZ - offset), Vector3.back);
        }
    }

    void MakeCover(Vector3 position, Vector3 facing)
    {
        if (Mathf.Abs(position.x) > 30f || Mathf.Abs(position.z) > 30f)
        {
            return;
        }
        GameObject coverGo = new GameObject("CoverPoint");
        coverGo.transform.SetParent(transform, false);
        coverGo.transform.position = position;
        CoverPoint cover = coverGo.AddComponent<CoverPoint>();
        cover.Facing = facing;
    }

    void SpawnSquads()
    {
        BlueSquad = MakeSquad("BlueSquad", Team.Blue, BlueHome, RedHome);
        RedSquad = MakeSquad("RedSquad", Team.Red, RedHome, BlueHome);

        Vector3[] offsets =
        {
            new Vector3(-3f, 0f, -3f),
            new Vector3(3f, 0f, -3f),
            new Vector3(-3f, 0f, 3f),
            new Vector3(3f, 0f, 3f)
        };

        for (int i = 0; i < offsets.Length; i++)
        {
            SpawnSoldier(Team.Blue, BlueHome + offsets[i], BlueSquad);
            SpawnSoldier(Team.Red, RedHome + offsets[i], RedSquad);
        }

        BlueSquad.Issue(Squad.Cmd.Hold, BlueHome);
        RedSquad.Issue(Squad.Cmd.Assault, BlueHome);
    }

    Squad MakeSquad(string name, Team team, Vector3 home, Vector3 enemyHome)
    {
        GameObject go = new GameObject(name);
        go.transform.SetParent(transform, false);
        go.transform.position = home;
        Squad squad = go.AddComponent<Squad>();
        squad.Team = team;
        squad.Home = home;
        squad.EnemyHome = enemyHome;
        return squad;
    }

    Soldier SpawnSoldier(Team team, Vector3 position, Squad squad)
    {
        GameObject go = new GameObject(team + "_Soldier");
        go.layer = SoldierLayer;
        go.transform.SetParent(transform, false);
        go.transform.position = position;

        CharacterController controller = go.AddComponent<CharacterController>();
        controller.height = 1.8f;
        controller.radius = 0.35f;
        controller.center = new Vector3(0f, 0.9f, 0f);

        Color teamColor = team == Team.Blue
            ? new Color(0.25f, 0.55f, 0.95f)
            : new Color(0.85f, 0.25f, 0.22f);

        GameObject visual = GameObject.CreatePrimitive(PrimitiveType.Capsule);
        visual.name = "Visual";
        Destroy(visual.GetComponent<Collider>());
        visual.layer = SoldierLayer;
        visual.transform.SetParent(go.transform, false);
        visual.transform.localPosition = new Vector3(0f, 1f, 0f);
        visual.GetComponent<Renderer>().sharedMaterial = Mat(teamColor);

        GameObject rifle = GameObject.CreatePrimitive(PrimitiveType.Cube);
        Destroy(rifle.GetComponent<Collider>());
        rifle.layer = SoldierLayer;
        rifle.transform.SetParent(visual.transform, false);
        rifle.transform.localPosition = new Vector3(0.22f, 0.35f, 0.45f);
        rifle.transform.localScale = new Vector3(0.12f, 0.12f, 0.9f);
        rifle.GetComponent<Renderer>().sharedMaterial = Mat(new Color(0.08f, 0.08f, 0.08f));

        GameObject ring = GameObject.CreatePrimitive(PrimitiveType.Cube);
        Destroy(ring.GetComponent<Collider>());
        ring.layer = 0;
        ring.transform.SetParent(go.transform, false);
        ring.transform.localPosition = new Vector3(0f, 0.03f, 0f);
        ring.transform.localScale = new Vector3(0.9f, 0.04f, 0.9f);
        ring.GetComponent<Renderer>().sharedMaterial = Mat(teamColor);

        Soldier soldier = go.AddComponent<Soldier>();
        soldier.Team = team;
        soldier.Squad = squad;
        soldier.Bind(visual.transform);

        SoldierBrain brain = go.AddComponent<SoldierBrain>();
        brain.Init(soldier, squad);
        squad.Members.Add(brain);
        AllSoldiers.Add(soldier);
        return soldier;
    }

    static Material Mat(Color color)
    {
        Shader shader = Shader.Find("Universal Render Pipeline/Lit");
        if (shader == null)
        {
            shader = Shader.Find("Standard");
        }
        if (shader == null)
        {
            shader = Shader.Find("Unlit/Color");
        }
        Material material = new Material(shader);
        if (material.HasProperty("_BaseColor"))
        {
            material.SetColor("_BaseColor", color);
        }
        if (material.HasProperty("_Color"))
        {
            material.SetColor("_Color", color);
        }
        return material;
    }

    public static void SpawnTracer(Vector3 from, Vector3 to, Color color)
    {
        GameObject tracerGo = new GameObject("Tracer");
        LineRenderer line = tracerGo.AddComponent<LineRenderer>();
        line.useWorldSpace = true;
        line.positionCount = 2;
        line.SetPosition(0, from);
        line.SetPosition(1, to);
        line.startWidth = 0.05f;
        line.endWidth = 0.02f;

        Shader shader = Shader.Find("Sprites/Default");
        if (shader == null)
        {
            shader = Shader.Find("Unlit/Color");
        }
        line.material = new Material(shader);
        line.startColor = color;
        line.endColor = new Color(color.r, color.g, color.b, 0f);
        UnityEngine.Object.Destroy(tracerGo, 0.06f);
    }
}
