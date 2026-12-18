<p align="center">
  <img src="./assets/readme/hero.svg" width="100%"
       alt="PowerShell Theme：把 Windows PowerShell 换成 deepcode 夜间界面，带鲸鱼欢迎页、全屏粒子背景、/showcli 索引树和 /ask 问答">
</p>

给 Windows PowerShell 5.1（Windows Terminal 宿主）装上 **deepcode** 夜间界面：
官方 DeepSeek 鲸鱼像素欢迎页、Claude Code 风格暖黑配色、全屏粒子背景、
键盘驱动的 `/showcli` 命令行索引树，以及走 DeepSeek API 的 `/ask` 问答与 `/model` 强度切换。
界面语言英文、命令说明中文，全部配置由本仓库管理、git 留痕。

## 效果

普通 PowerShell 主题（night）启动时：

```
D E E P S E E K
SYNTHESIZE INTELLIGENCE
H A R N E S S   O S

[ 01/01 ] AUTHORIZATION · REV 0.1.0 · 2026-12-14 12:50

DEEPSEEK HARNESS · ~/Desktop/powershell-theme · 12:50:16
❯
```

输入 `deepcode` 进入界面（鲸鱼欢迎页在左，提示在右，提示符变成 `deepcode > `）：

```
  [鲸鱼像素画]   D E E P S E E K
                 SYNTHESIZE INTELLIGENCE
                 H A R N E S S   O S
                 AUTHORIZATION · REV 0.1.0

                 /help  need help?
                 /calm  particle background mode    /showcli  cli index
                 /ask  ask deepseek    /exit  leave
                 Esc  clear screen and show welcome page

deepcode >
```

`/showcli` 的索引树（`DEEPCODE` 组包含 deepcode 自带命令）：

```
CLI INDEX
  1. DEEPCODE
  2. DEV TOOLS
  3. FILES
  4. LAUNCHERS
  5. SYSTEM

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
deepcode      # 进入 deepcode 界面（鲸鱼欢迎页 + 提示）
/showcli      # 命令行索引树
/calm         # 粒子背景：切换为 calm（另有 /wind /vortex /gravity /rain /burst）
$env:DEEPSEEK_API_KEY = 'sk-...'   # 开放平台 API key，`/ask` 需要
/ask 你是谁    # 向 deeplazy 提问（默认 deepseek-flash · medium）
/model        # 方向键选择模型与推理强度，Enter 确认
/exit         # 退出 deepcode，回到普通 PowerShell 主题
```

`install.ps1` 幂等可重跑，动手前自动备份 `settings.json` 与 profile。
主题只保留 night（`DSU Night`），不再安装 DSU Day。

## 用法

**deepcode 界面**：输入 `deepcode` 清屏并显示鲸鱼欢迎页，提示符变为 `deepcode > `；
函数随即返回 PowerShell 提示符，普通 PowerShell 命令（`ls`、`git status`、管道等）照常可用。
`/help` 输出完整英文命令参考，`/exit` 恢复普通 PowerShell 提示符与 night 调色板。
在 deepcode 模式下，**输入行为空时按 `Esc`** 会清屏并重画欢迎页（输入行有文字时保持默认的 RevertLine 行为）；
Esc 绑定在进入时注册、`/exit` 时恢复原绑定。

**主题（night only）**：单一配色方案 `DSU Night`（深色底 `#0b0b0c`、白字 `#f2f1ee`、强调橙 `#ff7500`）。
启动时把配色应用到当前标签（OSC 实时重绘）并写入 Windows Terminal 默认配色。
普通模式的启动横幅与提示符保持 DSU 开机界面风格。

**索引树**：`/showcli` 交互下钻——数字进组、`b` 返回、`q` 退出、敲命令名出详情、`/show<命令名>` 进入子命令子树；
也支持非交互快捷路径 `/showcli <命令名>` 与 `/showcli /show<命令名>`。
`DEEPCODE` 组收录 deepcode 自带命令（`deepcode`、`/calm`…`/burst`、`/ask`、`/model`、`/showcli`、`/help`、`/exit`），
其余为 DEV TOOLS / SYSTEM / FILES / LAUNCHERS 组精选 CLI；有子树的命令（`git`、`conda`、`npm`、`pnpm`、`pip`、`winget`、`netsh`）通过 `/show<命令名>` 进入子命令树。

**粒子背景**：Windows Terminal 的动画 GIF 背景（`backgroundImageStretchMode: uniformToFill`、透明度 0.5，新标签生效），
物理预设（calm/wind/vortex/gravity/rain/burst）参数写死在 [tools/make-particles.py](tools/make-particles.py)；
GIF 为 night 色板，当前档记在 `~/.ps-particles.json`，下次启动沿用。

四种效果实拍（night 色板）：

<p align="center">
  <img src="./assets/particles/particles-night-calm.gif" width="200" alt="/calm 无序运动"><img src="./assets/particles/particles-night-wind.gif" width="200" alt="/wind 疾风卷动"><img src="./assets/particles/particles-night-vortex.gif" width="200" alt="/vortex 双涡流"><img src="./assets/particles/particles-night-rain.gif" width="200" alt="/rain 密集下落">
</p>

<p align="center">`/calm` 无序运动　·　`/wind` 疾风卷动　·　`/vortex` 双涡流　·　`/rain` 密集下落</p>

**DeepSeek 问答（`/ask` 与 `/model`）**：先在当前 PowerShell 窗口设置
`$env:DEEPSEEK_API_KEY = 'sk-...'`（`platform.deepseek.com` 的开放平台 key）。
`/ask <question>` 以 deeplazy 身份调用 `https://api.deepseek.com/chat/completions`，
默认模型 `deepseek-flash`（DeepSeek-V4.1-Flash-1214）、推理强度 `medium`、开启 thinking；
对话历史保存在内存中，`/ask /new` 清空。
`/model` 在真实终端里是方向键菜单（`↑/↓` 移动、`Enter` 确认、`Esc` 取消），
模型（Flash-1214 / V4-Pro-0813）与强度（low/medium/high/max）的组合选单；
也支持 `/model 5`、`/model flash high` 这类直接写法。
响应按 UTF-8 解码，key 自动去首尾空格与成对引号；401 时会打印掩码 key、长度与 base URL。
可用 `$env:DEEPSEEK_BASE_URL` 覆盖 API base。

## 文件布局

| 文件 | 作用 |
|---|---|
| `src/dsu-theme.ps1` | night 主题核心：色板、banner、prompt、高亮映射、设置写入 |
| `src/deepcode.ps1` | deepcode 界面：鲸鱼欢迎页、提示符、Esc、/help、/ask、/model、/exit |
| `src/showcli.ps1` | CLI 索引树：交互浏览、子树与示范用法 |
| `src/particles.ps1` | 粒子背景：斜杠命令、全屏挂载、状态文件 |
| `assets/deepcode/` | 鲸鱼像素掩码 `whale-pixel.txt` 与源 SVG（来自 Wikimedia Commons 的 DeepSeek 图标） |
| `assets/particles/` | night 粒子 GIF（由 `tools/make-particles.py` 生成） |
| `tools/make-particles.py` | 粒子 GIF 生成器（物理引擎 + 预设参数，单一真相） |
| `data/cli-index.psd1` | 索引数据：精选命令组 + DEEPCODE 组 + 子命令子树（唯一数据源） |
| `tools/build-cli-index.ps1` | 从清单与子树表重新生成索引数据（校验顶层命令存在） |
| `tools/check.ps1` | 一键检查链：恢复 BOM → 语法检查 → 全部 Pester 套件 + SVG 检查 |
| `tools/pre-commit.ps1` + `hooks/pre-commit` | 提交门：BOM 必带、`prototype/` 不进 main |
| `CODING_STANDARDS.md` | 评审用编码标准（运算符优先级、自动变量、测试隔离等） |
| `install.ps1` | 幂等安装器（备份、写配色、接线 profile、激活 hook） |
| `tests/*.Tests.ps1` | 主题、索引树、粒子、deepcode 四套 Pester 测试（数量以 `tools/check.ps1` 全绿为准） |
| `GLOSSARY.md` | 项目术语表 |

## 开发

```powershell
Set-ExecutionPolicy -Scope Process Bypass -Force   # 仅测试进程
.\tools\check.ps1   # 恢复 BOM → 语法检查 → 全部 Pester 套件 + SVG 检查，一条命令全绿
```

提交前由 pre-commit hook 把关；评审规则见 [CODING_STANDARDS.md](CODING_STANDARDS.md)。所有 `.ps1`/`.psd1` 必须带 UTF-8 BOM——PowerShell 5.1 会把无 BOM 文件按 GBK 解码，非 ASCII 字符乱码甚至语法崩坏，`check.ps1` 自动修复。

## 已知约束

- 语法高亮受 PSReadLine 2.0 的 16 色限制，真彩色靠 `DSU Night` 的 16 色调色板映射（见 `GLOSSARY.md`）。
- banner 与 prompt 用 ANSI 24 位真彩色，仅在 Windows Terminal 的 ConPTY 下渲染；旧 conhost 不保证。
- 终端没有 letter-spacing，宽字距以字符间空格近似。
- `/calm`、`/model`、`/exit` 等斜杠命令在表达式/管道上下文需写成 `& /calm`。
- 受限宿主（如 DSH 终端以 AllSigned 级策略启动 PowerShell）会拦未签名模块；profile 首行的进程级 Bypass 自动解围，不改系统策略。
- deepcode 的 `Esc` 欢迎页依赖 PSReadLine 的 `Esc` 键绑定；`/ask` 依赖 Windows PowerShell 5.1 自带的 `System.Net.Http.HttpClient`。
- 只保留 night 模式；旧的 `/day`、`DSU Day` 与 `~/.ps-theme.json` 状态文件已移除。

## 备份

安装器每次运行都会对 `settings.json` 与 profile 留 `.bak-YYYYMMDD-HHmmss` 备份（原文件同目录）。改动前另可手动：

```powershell
Copy-Item "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json" settings.json.manual-bak
```
