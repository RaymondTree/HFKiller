namespace HFKiller;

/// <summary>
/// 程序入口。
/// 
/// 用法:
///   HFKiller.exe          → 默认模式：提权 + 执行清理流程（阶段1）
///   HFKiller.exe --kill   → 直接执行阶段1（需已有管理员权限）
///   HFKiller.exe --clean  → 执行阶段2清理（由 RunOnce 自动触发）
///   HFKiller.exe --cmd    → 提权后启动 SYSTEM cmd.exe
///   HFKiller.exe --ps     → 提权后启动 SYSTEM powershell.exe
///   HFKiller.exe --full   → 提权后以 winlogon 为父进程运行同目录下的 full.bat（无应用内清理/自启）
/// </summary>
internal static class Program
{
    private static int Main(string[] args)
    {
        if (args.Length > 0)
        {
            switch (args[0])
            {
                case "--kill":
                    KillLogic.Execute();
                    return 0;

                case "--clean":
                    KillLogic.DoCleanup();
                    return 0;

                case "--cmd":
                    return TokenExploit.Run("cmd");

                case "--ps":
                    return TokenExploit.Run("ps");

                case "--full":
                    return TokenExploit.Run("full");
            }
        }

        return TokenExploit.Run("kill");
    }
}
