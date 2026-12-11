# 华附电子阅览室破解工具（HFkiller_full）v0.1.0

**华附电子阅览室破解工具** — 一个提权工具，用于完全移除华附（HuaFu）电子阅览室管理系统的客户端、远程管理软件、键盘锁以及后端服务。

> 当前版本：**v0.1.0**。发版时改 `build_and_package.bat` 顶部的 `VERSION` 变量，脚本会把版本号写进分发包文件名和前端页面。

> ⚠️ 本项目仅用于学习和研究目的，请勿用于非法用途。使用即代表你自行承担全部责任。

---

## 项目简介

HFKiller_full 是一个 Windows 提权工具：

- 利用内核提权漏洞将当前进程权限提升到 SYSTEM
- 提权后支持三种运行模式：
  - `--cmd` → 提权后打开 SYSTEM 权限的 cmd（交互式）
  - `--ps`  → 提权后打开 SYSTEM 权限的 PowerShell（交互式）
  - `--full` → 提权后自动执行本目录下的 `full.bat`（非交互，一次到位）
- `--full` 模式执行 `full.bat` 前会先删除键盘映射（Scancode Map）解锁键盘
- `full.bat` 内部完成清理逻辑：杀远控/阅读客户端进程、删相关目录、建 admin 账户、注册自启任务、复制到 `C:\data\` 等

> 本版本的清理逻辑全部放在 `full.bat` 里，主程序（.exe）本身不做任何文件删除、注册表修改或自启项注册（键盘映射删除除外），行为可控、可审查。

## 仓库目录结构

```
HFKiller/
├── HFKiller.csproj          # .NET 9 项目文件（单文件 + link 裁剪 + 自包含）
├── Program.cs               # 程序入口（--kill / --clean / --cmd / --ps / --full）
├── Exploit.cs               # 提权核心（Token 竞态漏洞）+ --full 分支逻辑
├── KillLogic.cs             # 应用内清理逻辑（--kill / --clean 使用）
├── SaveModeExploit.cs       # 旧版 .NET Framework 单文件提权实现（参考）
├── SaveModeKillLogic.cs     # 旧版保存模式清理逻辑（参考）
├── NativeMethods.cs         # P/Invoke 原生方法声明
├── ProcessHelper.cs         # 进程辅助工具
├── full.bat                 # ★ --full 模式执行的批处理脚本（清理+自启逻辑）
├── LICENSE                  # Apache License 2.0
├── NOTICE                   # 声明文件
├── index.html               # 前端页模板（含 __VERSION__ / __ZIP__ 占位符，构建时注入版本）
├── build_and_package.bat    # ★ 一键编译 + 打包脚本（推荐）
├── build.bat                # 仅编译（csc.exe 老式路径）
├── build_save_mode.bat      # 旧版保存模式编译脚本
├── ps.zip                   # 内置 PowerShell 运行时压缩包
└── src/                     # Wiki 文档（安装、使用、故障排查等）
```

## 在 Windows 上编译打包

**只需运行：**

```bat
build_and_package.bat
```

该脚本自动完成：

1. `dotnet publish HFKiller.csproj -c Release -r win-x64 --self-contained true /p:PublishSingleFile=true /p:PublishTrimmed=true -o build\`
2. 清理并创建暂存目录 `staging\HFkiller_full\`
3. 把 `HFkiller_full.exe`、`HFkiller_full.pdb` 复制到暂存目录
4. 把 `full.bat` 复制到暂存目录（--full 模式运行时会用到）
5. 把 `ps.zip` 解压后**递归**（`xcopy /E`）把里面的 `ps\*` 内容拷到暂存根目录（`powershell1.exe` 等直接在根目录，无 `ps/` 层）
6. 用 Windows 自带 `tar`（不可用时回退到 `Compress-Archive`）打包用户下载包 `HFkiller_full_<VERSION>.zip`
7. 组装 **`web/` 部署目录**：把根目录 `index.html` 模板的 `__VERSION__`/`__ZIP__` 注入当前版本号，连同带版本号的分发包**平铺**写进 `web/`
8. 把 `web/` 预打包成 `HFkiller_full_CF_upload.zip`（方便上传）

> 需要已安装 **.NET 9 SDK**。

### 产物

- **`web/`**（★ 上传 Cloudflare Pages 的目录）
  - `web/index.html` — 已注入版本号
  - `web/HFkiller_full_v0.1.0.zip` — 页面自动下载的分发包
- **`HFkiller_full_CF_upload.zip`** — 上述 `web/` 的预打包版
- **`HFkiller_full_v0.1.0.zip`**（项目根）— 独立的用户分发包

### 用户分发包内容（解压即得）

```
HFkiller_full/
├── HFkiller_full.exe       # 主程序
├── HFkiller_full.pdb       # 调试符号文件
├── full.bat                # 清理批处理脚本（--full 时执行）
├── powershell1.exe         # 内置 PowerShell 运行时
└── ...（其余 PowerShell 运行时文件）
```

## 部署到 Cloudflare Pages

1. 编译打包后，把 **`web/` 目录**上传到 Cloudflare Pages（或解压 `HFkiller_full_CF_upload.zip` 得到 `web/` 再传）
2. 项目设置：
   - **Build command（构建命令）：留空**
   - **Output directory（输出目录）：`web`**
3. 发布后访问 `*.pages.dev`，页面会自动下载 `HFkiller_full_v0.1.0.zip`

## 使用

### 命令行参数

| 命令 | 说明 |
|---|---|
| `HFkiller_full.exe` | 提权后自动执行清理并重启（KillLogic） |
| `HFkiller_full.exe --kill` | 直接执行应用内清理流程（需已有管理员权限） |
| `HFkiller_full.exe --clean` | 执行阶段 2 清理（由 RunOnce 自动触发） |
| `HFkiller_full.exe --cmd` | 提权后打开 SYSTEM 权限的 cmd |
| `HFkiller_full.exe --ps` | 提权后打开 SYSTEM 权限的 PowerShell |
| `HFkiller_full.exe --full` | ★ 提权后自动删除键盘映射，然后以 SYSTEM 权限运行本目录下的 `full.bat` |

### 运行方式（用内置 PowerShell）

解压 `HFkiller_full.zip` 后，用目录里自带的 `powershell1.exe` 运行主程序：

```powershell
# 进入 HFkiller_full 目录
.\powershell1.exe
# 在 PowerShell 里执行 --full 模式
.\HFkiller_full.exe --full
```

`--full` 模式会：
1. 提权到 SYSTEM
2. 删除 `HKLM\SYSTEM\CurrentControlSet\Control\Keyboard Layout` 下的 `Scancode Map`（解锁键盘）
3. 以 winlogon.exe 为父进程，SYSTEM 权限执行 `cmd /c "full.bat"`（与本目录同级）
4. 等待 `full.bat` 执行完毕后退出

> 注意：工具仅在 **Windows x64** 上运行。

## 作者

- **主要作者**：RaymondTree
- **原始作者**：Zxi2233 & Harry20120330

## 许可证

Apache License 2.0
