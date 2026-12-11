using System;
using System.Diagnostics;

namespace HFKiller;

/// <summary>
/// 通用工具方法：进程执行、控制台辅助。
/// </summary>
internal static class ProcessHelper
{
    /// <summary>
    /// 以隐藏窗口方式运行外部命令，返回退出码。
    /// </summary>
    internal static int RunCommand(string fileName, string arguments)
    {
        try
        {
            using var process = Process.Start(new ProcessStartInfo
            {
                FileName               = fileName,
                Arguments              = arguments,
                UseShellExecute        = false,
                CreateNoWindow         = true,
                RedirectStandardOutput = true,
                RedirectStandardError  = true,
            });

            // 必须异步排空 stdout/stderr，否则缓冲区满时子进程会死锁
            process!.BeginOutputReadLine();
            process.BeginErrorReadLine();
            process.WaitForExit();
            return process.ExitCode;
        }
        catch
        {
            return -1;
        }
    }

    /// <summary>
    /// 启用控制台的 ANSI 转义序列支持（Windows 10+）。
    /// </summary>
    internal static void EnableAnsiConsole()
    {
        NativeMethods.SetConsoleOutputCP(65001);
        var handle = NativeMethods.GetStdHandle(NativeMethods.STD_OUTPUT_HANDLE);
        NativeMethods.GetConsoleMode(handle, out uint mode);
        NativeMethods.SetConsoleMode(handle, mode | NativeMethods.ENABLE_VIRTUAL_TERMINAL_PROCESSING);
    }

    /// <summary>
    /// 通过进程名获取 PID（仅取第一个匹配）。
    /// </summary>
    internal static uint GetPidByName(string processName)
    {
        var name = System.IO.Path.GetFileNameWithoutExtension(processName);
        foreach (var p in Process.GetProcessesByName(name))
        {
            return (uint)p.Id;
        }
        return 0;
    }
}
