using UnityEngine;

/// <summary>
/// 演示 HUD：用按钮给蓝方小队下达命令，观察 AI 的推进/找掩体/探头射击。
/// </summary>
public class DemoHud : MonoBehaviour
{
    Vector3 center = Vector3.zero;

    void OnGUI()
    {
        if (DemoBootstrap.Instance == null ||
            DemoBootstrap.BlueSquad == null ||
            DemoBootstrap.RedSquad == null)
        {
            return;
        }

        int blue = DemoBootstrap.BlueSquad.AliveCount();
        int red = DemoBootstrap.RedSquad.AliveCount();

        GUILayout.BeginArea(new Rect(16f, 16f, 330f, 520f), GUI.skin.box);
        GUILayout.Label("Defilade Unity 切片");
        GUILayout.Label("蓝方(你) 存活 " + blue + " / 4");
        GUILayout.Label("红方(AI) 存活 " + red + " / 4");
        GUILayout.Space(8f);

        if (GUILayout.Button("推进 MOVE"))
        {
            DemoBootstrap.BlueSquad.Issue(Squad.Cmd.Move, center);
        }
        if (GUILayout.Button("坚守 HOLD"))
        {
            DemoBootstrap.BlueSquad.Issue(Squad.Cmd.Hold, DemoBootstrap.BlueHome);
        }
        if (GUILayout.Button("压制 SUPPRESS"))
        {
            DemoBootstrap.BlueSquad.Issue(Squad.Cmd.Suppress, center);
        }
        if (GUILayout.Button("左翼 FLANK L"))
        {
            DemoBootstrap.BlueSquad.Issue(Squad.Cmd.FlankLeft, center);
        }
        if (GUILayout.Button("右翼 FLANK R"))
        {
            DemoBootstrap.BlueSquad.Issue(Squad.Cmd.FlankRight, center);
        }
        if (GUILayout.Button("强攻 ASSAULT"))
        {
            DemoBootstrap.BlueSquad.Issue(Squad.Cmd.Assault, DemoBootstrap.RedHome);
        }
        if (GUILayout.Button("撤退 WITHDRAW"))
        {
            DemoBootstrap.BlueSquad.Issue(Squad.Cmd.Withdraw, DemoBootstrap.BlueHome);
        }

        GUILayout.Space(8f);
        GUILayout.Label("当前命令：" + DemoBootstrap.BlueSquad.Command);
        if (blue == 0)
        {
            GUILayout.Label("蓝方全灭，红方获胜");
        }
        else if (red == 0)
        {
            GUILayout.Label("红方全灭，蓝方获胜");
        }
        GUILayout.EndArea();

        GUI.Label(
            new Rect(16f, Screen.height - 40f, 1000f, 24f),
            "灰色矮墙=掩体（蹲下可挡视线），深灰高墙=阻挡。蓝方按命令行动，红方自动进攻。");
    }
}
