<p align="center">
  <img src="./assets/readme/hero.svg" width="100%"
       alt="PowerShell Theme：把 Windows PowerShell 换成 dsh 开机界面风格的双主题终端，外加一棵键盘驱动的 CLI 索引树">
</p>

给 Windows PowerShell 5.1（Windows Terminal 宿主）装上取自
[dsh-startup-screen](https://github.com/6shenhonghong9/dsh-startup-screen) 的开机界面视觉：
`/day`、`/night` 一键切换暖白/深色双主题，`/showcli` 打开一棵「脱离鼠标」的命令行索引树。
界面语言英文、命令说明中文，全部配置由本仓库管理、git 留痕。

## 效果

启动时（白天主题）：

```
D E E P S E E K
SYNTHESIZE INTELLIGENCE
H A R N E S S   O S

[ 01/01 ] AUTHORIZATION · REV 0.1.0 · 2026-12-14 12:50

DEEPSEEK HARNESS · ~/Desktop/powershell-theme · 12:50:16
❯
```

`/showcli` 的索引树：

```
CLI INDEX
  1. DEV TOOLS  (11)
  2. SYSTEM     (14)
  3. FILES      (8)
  4. LAUNCHERS  (17)
  5. DSU Theme  (3)

Number = group, command = detail, /show<command> = subtree, q = quit
```

无子树命令的详情页内嵌示范用法：

```
╔═ scp ════════════
║ scp: [在本地与服务器之间传文件]
║ Category: DEV TOOLS
║ Usage: scp <file> user@host:<path>
║   Example: scp report.pdf matri@192.168.1.5:~/docs
║ Usage: scp user@host:<path> <local>
║   Example: scp matri@192.168.1.5:~/data.csv .
║ Usage: scp -r <dir> user@host:<path>
║   Example: scp -r project/ matri@192.168.1.5:~/backup
╚════════════════════════════════════
```

## 快速开始

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1   # 写入配色方案、接线 profile、激活 hook
. $PROFILE                                                           # 重载当前会话
/day     # 白天（暖白）
/night   # 黑夜（深色）
/showcli # 命令行索引树
/calm    # 粒子背景：无序运动（默认）
/wind    # 粒子背景：疾风卷动
/vortex  # 粒子背景：双涡流
/gravity # 粒子背景：重力沉降
/rain    # 粒子背景：密集下落
/burst   # 粒子背景：三涡流风暴
```

`install.ps1` 幂等可重跑，动手前自动备份 `settings.json` 与 profile。

## 用法

**主题切换**：`/day` / `/night` 即时生效——当前标签的背景、前景与 16 色调色板实时重绘（OSC 序列），新标签由 Windows Terminal 的 `DSU Day` / `DSU Night` 配色方案接管；上次选择写入 `~/.ps-theme.json`，下次启动沿用；`TERM_THEME` 同步翻转（Cursor CLI 等读取它的工具不受影响）。

**索引树**：`/showcli` 交互下钻——数字进组、`b` 返回、`q` 退出、敲命令名出详情、`/show<命令名>` 进入子命令子树；也支持非交互快捷路径 `/showcli <命令名>` 与 `/showcli /show<命令名>`。有子树的命令共七棵（`git`、`conda`、`npm`、`pnpm`、`pip`、`winget`、`netsh`），叶子带 `Usage` 模板与 `Example` 示例；其余命令的详情页内嵌示范用法块（1–3 个模式）。

**粒子背景**：Windows Terminal 的动画 GIF 背景（`stretchMode: none`、透明度 0.5，新标签生效），六档物理预设（calm/wind/vortex/gravity/rain/burst）参数写死在 [tools/make-particles.py](tools/make-particles.py)；GIF 颜色跟随主题——`/day` 之后自动换暖白色板，当前档记在 `~/.ps-particles.json`，下次启动沿用。

四种效果实拍（night 色板，day 为对应暖白色板）：

| `/calm` 无序运动 | `/wind` 疾风卷动 | `/vortex` 双涡流 | `/rain` 密集下落 |
|---|---|---|---|
| <img src="./assets/particles/particles-night-calm.gif" width="220" alt="calm：粒子在湍流中无序漂移"> | <img src="./assets/particles/particles-night-wind.gif" width="220" alt="wind：粒子被横向风场卷动"> | <img src="./assets/particles/particles-night-vortex.gif" width="220" alt="vortex：两个涡流点搅动粒子"> | <img src="./assets/particles/particles-night-rain.gif" width="220" alt="rain：粒子密集下落"> |

## 文件布局

| 文件 | 作用 |
|---|---|
| `src/dsu-theme.ps1` | 主题核心：色板、banner、prompt、高亮映射、切换函数 |
| `src/showcli.ps1` | CLI 索引树：交互浏览、子树与示范用法 |
| `src/particles.ps1` | 粒子背景：六档斜杠命令、主题联动、状态文件 |
| `assets/particles/` | 12 枚粒子 GIF（2 主题 × 6 预设） |
| `tools/make-particles.py` | 粒子 GIF 生成器（物理引擎 + 预设参数，单一真相） |
| `data/cli-index.psd1` | 索引数据：五组精选命令 + 七棵子树（唯一数据源） |
| `tools/build-cli-index.ps1` | 从清单与子树表重新生成索引数据（校验顶层命令存在） |
| `tools/check.ps1` | 一键检查链：恢复 BOM → 语法检查 → 全部 Pester 套件 |
| `tools/pre-commit.ps1` + `hooks/pre-commit` | 提交门：BOM 必带、`prototype/` 不进 main |
| `CODING_STANDARDS.md` | 评审用编码标准（运算符优先级、自动变量、测试隔离等） |
| `install.ps1` | 幂等安装器（备份、写配色、接线 profile、激活 hook） |
| `tests/*.Tests.ps1` | 主题、索引树、粒子三套 Pester 测试（数量以 `tools/check.ps1` 全绿为准） |
| `GLOSSARY.md` | 项目术语表 |

## 开发

```powershell
Set-ExecutionPolicy -Scope Process Bypass -Force   # 仅测试进程
.\tools\check.ps1   # 恢复 BOM → 语法检查 → 全部 Pester 套件，一条命令全绿
```

提交前由 pre-commit hook 把关；评审规则见 [CODING_STANDARDS.md](CODING_STANDARDS.md)。所有 `.ps1`/`.psd1` 必须带 UTF-8 BOM——PowerShell 5.1 会把无 BOM 文件按 GBK 解码，非 ASCII 字符乱码甚至语法崩坏，`check.ps1` 自动修复。

## 已知约束

- 语法高亮受 PSReadLine 2.0 的 16 色限制，真彩色靠两套 16 色调色板映射（见 `GLOSSARY.md`）。
- banner 与 prompt 用 ANSI 24 位真彩色，仅在 Windows Terminal 的 ConPTY 下渲染；旧 conhost 不保证。
- 终端没有 letter-spacing，宽字距以字符间空格近似。
- `/day`、`/night` 等斜杠命令在表达式/管道上下文需写成 `& /day`。
- 受限宿主（如 DSH 终端以 AllSigned 级策略启动 PowerShell）会拦未签名模块；profile 首行的进程级 Bypass 自动解围，不改系统策略。

## 备份

安装器每次运行都会对 `settings.json` 与 profile 留 `.bak-YYYYMMDD-HHmmss` 备份（原文件同目录）。改动前另可手动：

```powershell
Copy-Item "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json" settings.json.manual-bak
```
