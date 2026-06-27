using System;
using System.Runtime.InteropServices;

#nullable enable

namespace HFKiller;

/// <summary>
/// Windows Native API P/Invoke 声明。
/// 将所有 DllImport 集中管理，便于审计和维护。
/// </summary>
internal static partial class NativeMethods
{
    // ── 常量 ──────────────────────────────────────────────────────
    internal const uint TOKEN_ALL_ACCESS                = 0xF01FF;
    internal const uint PROCESS_ALL_ACCESS              = 0x1FFFFF;
    internal const uint MEM_COMMIT                      = 0x1000;
    internal const uint PAGE_READWRITE                  = 0x04;
    internal const uint EXTENDED_STARTUPINFO_PRESENT    = 0x00080000;
    internal const uint CREATE_NEW_CONSOLE              = 0x00000010;
    internal const int  PROC_THREAD_ATTRIBUTE_PARENT    = 0x00020000;
    internal const uint ENABLE_VIRTUAL_TERMINAL_PROCESSING = 0x0004;
    internal const int  STD_OUTPUT_HANDLE               = -11;

    // ── 结构体 ────────────────────────────────────────────────────

    [StructLayout(LayoutKind.Sequential)]
    internal struct PROCESS_INFORMATION
    {
        public IntPtr hProcess;
        public IntPtr hThread;
        public uint   dwProcessId;
        public uint   dwThreadId;
    }

    [StructLayout(LayoutKind.Sequential)]
    internal struct STARTUPINFOA
    {
        public uint   cb;
        public IntPtr lpReserved;
        public IntPtr lpDesktop;
        public IntPtr lpTitle;
        public uint   dwX, dwY, dwXSize, dwYSize;
        public uint   dwXCountChars, dwYCountChars;
        public uint   dwFillAttribute;
        public uint   dwFlags;
        public ushort wShowWindow;
        public ushort cbReserved2;
        public IntPtr lpReserved2;
        public IntPtr hStdInput;
        public IntPtr hStdOutput;
        public IntPtr hStdError;
    }

    // ── ntdll.dll ─────────────────────────────────────────────────

    [DllImport("ntdll.dll")]
    internal static extern int NtQueryInformationToken(
        IntPtr TokenHandle,
        int    TokenInformationClass,
        IntPtr TokenInformation,
        uint   TokenInformationLength,
        out uint ReturnLength);

    [DllImport("ntdll.dll")]
    internal static extern int NtQuerySystemInformation(
        int    SystemInformationClass,
        IntPtr SystemInformation,
        uint   SystemInformationLength,
        out uint ReturnLength);

    // ── kernel32.dll ──────────────────────────────────────────────

    [DllImport("kernel32.dll")]
    internal static extern IntPtr GetCurrentProcess();

    [DllImport("kernel32.dll")]
    internal static extern bool OpenProcessToken(
        IntPtr ProcessHandle, uint DesiredAccess, out IntPtr TokenHandle);

    [DllImport("kernel32.dll")]
    internal static extern IntPtr OpenProcess(
        uint dwDesiredAccess, bool bInheritHandle, uint dwProcessId);

    [DllImport("kernel32.dll")]
    internal static extern IntPtr VirtualAlloc(
        IntPtr lpAddress, uint dwSize, uint flAllocationType, uint flProtect);

    [DllImport("kernel32.dll")]
    internal static extern IntPtr GetStdHandle(int nStdHandle);

    [DllImport("kernel32.dll")]
    internal static extern bool GetConsoleMode(IntPtr hConsoleHandle, out uint lpMode);

    [DllImport("kernel32.dll")]
    internal static extern bool SetConsoleMode(IntPtr hConsoleHandle, uint dwMode);

    [DllImport("kernel32.dll")]
    internal static extern bool SetConsoleOutputCP(uint wCodePageID);

    [DllImport("kernel32.dll")]
    internal static extern uint GetTickCount();

    [DllImport("kernel32.dll")]
    internal static extern bool CloseHandle(IntPtr hObject);

    [DllImport("kernel32.dll")]
    internal static extern uint GetProcessId(IntPtr Process);

    [DllImport("kernel32.dll")]
    internal static extern bool InitializeProcThreadAttributeList(
        IntPtr lpAttributeList, int dwAttributeCount, int dwFlags, ref IntPtr lpSize);

    [DllImport("kernel32.dll")]
    internal static extern bool UpdateProcThreadAttribute(
        IntPtr lpAttributeList, uint dwFlags, IntPtr Attribute,
        IntPtr lpValue, IntPtr cbSize, IntPtr lpPreviousValue, IntPtr lpReturnSize);

    [DllImport("kernel32.dll", CharSet = CharSet.Ansi)]
    internal static extern bool CreateProcessA(
        string? lpApplicationName,
        string  lpCommandLine,
        IntPtr  lpProcessAttributes,
        IntPtr  lpThreadAttributes,
        bool    bInheritHandles,
        uint    dwCreationFlags,
        IntPtr  lpEnvironment,
        string? lpCurrentDirectory,
        IntPtr  lpStartupInfo,
        out PROCESS_INFORMATION lpProcessInformation);
}
