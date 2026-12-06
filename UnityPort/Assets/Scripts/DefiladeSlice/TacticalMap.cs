using System.Collections.Generic;
using UnityEngine;

/// <summary>
/// 战术网格 + A* 寻路。
/// 对应 Godot 项目里 tactical_map.gd 的 AStarGrid2D 用法。
/// </summary>
public class TacticalMap
{
    static readonly int[] DX = { 1, -1, 0, 0, 1, 1, -1, -1 };
    static readonly int[] DZ = { 0, 0, 1, -1, 1, -1, 1, -1 };

    readonly Vector3 origin;
    readonly int width;
    readonly int height;
    readonly float cellSize;
    readonly bool[,] walkable;

    public TacticalMap(Vector3 center, float size, float cellSize = 1f)
    {
        this.cellSize = Mathf.Max(0.25f, cellSize);
        width = Mathf.CeilToInt(size / this.cellSize);
        height = width;
        origin = center - new Vector3(size * 0.5f, 0f, size * 0.5f);
        walkable = new bool[width, height];
        Build();
    }

    void Build()
    {
        Vector3 half = new Vector3(cellSize * 0.45f, 0.35f, cellSize * 0.45f);
        for (int x = 0; x < width; x++)
        {
            for (int z = 0; z < height; z++)
            {
                Vector3 center = CellCenter(x, z) + Vector3.up * 0.9f;
                Collider[] hits = Physics.OverlapBox(
                    center,
                    half,
                    Quaternion.identity,
                    DemoBootstrap.ObstacleMask,
                    QueryTriggerInteraction.Ignore);
                walkable[x, z] = hits.Length == 0;
            }
        }

        for (int x = 0; x < width; x++)
        {
            walkable[x, 0] = false;
            walkable[x, height - 1] = false;
        }
        for (int z = 0; z < height; z++)
        {
            walkable[0, z] = false;
            walkable[width - 1, z] = false;
        }
    }

    Vector3 CellCenter(int x, int z)
    {
        return origin + new Vector3((x + 0.5f) * cellSize, 0f, (z + 0.5f) * cellSize);
    }

    bool ToCell(Vector3 world, out int x, out int z)
    {
        x = Mathf.FloorToInt((world.x - origin.x) / cellSize);
        z = Mathf.FloorToInt((world.z - origin.z) / cellSize);
        return x >= 0 && z >= 0 && x < width && z < height;
    }

    public bool IsWalkable(Vector3 world)
    {
        int x;
        int z;
        return ToCell(world, out x, out z) && walkable[x, z];
    }

    public List<Vector3> FindPath(Vector3 from, Vector3 to)
    {
        int sx;
        int sz;
        int tx;
        int tz;
        if (!ToCell(from, out sx, out sz) || !ToCell(to, out tx, out tz))
        {
            return null;
        }
        if (!walkable[sx, sz] && !FindNearestWalkable(sx, sz, out sx, out sz))
        {
            return null;
        }
        if (!walkable[tx, tz] && !FindNearestWalkable(tx, tz, out tx, out tz))
        {
            return null;
        }

        int total = width * height;
        float[] g = new float[total];
        float[] f = new float[total];
        int[] cameFrom = new int[total];
        bool[] closed = new bool[total];
        for (int i = 0; i < total; i++)
        {
            g[i] = float.MaxValue;
            f[i] = float.MaxValue;
            cameFrom[i] = -1;
        }

        int start = sx * height + sz;
        int goal = tx * height + tz;
        List<int> open = new List<int>();
        g[start] = 0f;
        f[start] = Heuristic(sx, sz, tx, tz);
        open.Add(start);

        while (open.Count > 0)
        {
            int bestIndex = 0;
            for (int i = 1; i < open.Count; i++)
            {
                if (f[open[i]] < f[open[bestIndex]])
                {
                    bestIndex = i;
                }
            }

            int current = open[bestIndex];
            open.RemoveAt(bestIndex);
            if (current == goal)
            {
                return Reconstruct(cameFrom, current);
            }
            closed[current] = true;

            int cx = current / height;
            int cz = current % height;
            for (int d = 0; d < 8; d++)
            {
                int nx = cx + DX[d];
                int nz = cz + DZ[d];
                if (nx < 0 || nz < 0 || nx >= width || nz >= height || !walkable[nx, nz])
                {
                    continue;
                }

                // 禁止贴着墙角斜切。
                if (d >= 4 && (!walkable[cx + DX[d], cz] || !walkable[cx, cz + DZ[d]]))
                {
                    continue;
                }

                int next = nx * height + nz;
                if (closed[next])
                {
                    continue;
                }

                float step = d >= 4 ? 1.41421356f : 1f;
                float tentative = g[current] + step;
                if (tentative < g[next])
                {
                    cameFrom[next] = current;
                    g[next] = tentative;
                    f[next] = tentative + Heuristic(nx, nz, tx, tz);
                    if (!open.Contains(next))
                    {
                        open.Add(next);
                    }
                }
            }
        }
        return null;
    }

    static float Heuristic(int x, int z, int tx, int tz)
    {
        float dx = Mathf.Abs(x - tx);
        float dz = Mathf.Abs(z - tz);
        return Mathf.Max(dx, dz) + 0.41421356f * Mathf.Min(dx, dz);
    }

    bool FindNearestWalkable(int x, int z, out int resultX, out int resultZ)
    {
        for (int radius = 1; radius <= 6; radius++)
        {
            for (int dx = -radius; dx <= radius; dx++)
            {
                for (int dz = -radius; dz <= radius; dz++)
                {
                    if (Mathf.Abs(dx) != radius && Mathf.Abs(dz) != radius)
                    {
                        continue;
                    }
                    int nx = x + dx;
                    int nz = z + dz;
                    if (nx >= 0 && nz >= 0 && nx < width && nz < height && walkable[nx, nz])
                    {
                        resultX = nx;
                        resultZ = nz;
                        return true;
                    }
                }
            }
        }
        resultX = x;
        resultZ = z;
        return false;
    }

    List<Vector3> Reconstruct(int[] cameFrom, int current)
    {
        List<Vector3> path = new List<Vector3>();
        while (current >= 0)
        {
            int x = current / height;
            int z = current % height;
            path.Add(CellCenter(x, z));
            current = cameFrom[current];
        }
        path.Reverse();
        if (path.Count > 0)
        {
            path.RemoveAt(0); // 起点格不用再走
        }
        return path;
    }
}
