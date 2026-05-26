# HFKiller

A brute-force cleanup tool for the Huafu reading room management system. Completely removes the reading room client, remote management software, keyboard locks, and back-end services.

## Usage

| Command | Description |
|---|---|
| `main.exe` | 提权后自动执行清理并重启 |
| `main.exe --cmd` | 提权后打开 SYSTEM 权限 cmd |
| `main.exe --ps` | 提权后打开 SYSTEM 权限 powershell |

## Compilation

```shell
your_dotnet_path/csc.exe /unsafe /optimize /platform:x64 /out:x64\main.exe Exploit.cs KillLogic.cs
```

或运行 `build.bat`。

## License

Apache License 2.0 © Zxi2233 & Harry20120330

This project is for educational purposes only. Do not use it for illegal purposes.
