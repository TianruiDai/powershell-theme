# Windows PowerShell 主题项目

把本机 Windows PowerShell 5.1（宿主为 Windows Terminal）的终端外观，改造成取自 `dsh-startup-screen` 的开机界面风格，并用 `/day`、`/night` 两条命令在白天/黑夜两套主题间切换。

## Language

**主题（Theme）**:
一套完整的 PowerShell 终端外观，由四层组成：**终端配色方案**、**启动横幅**、**提示符**、**语法高亮**。切换主题即同步切换这四层。
_Avoid_: 皮肤、配色方案（单独指配色时用"终端配色方案"）

**终端配色方案（Color scheme）**:
Windows Terminal 的配色定义：背景色、前景色与 16 色调色板。白天与黑夜各有一套，命名为 `DSU Day` 与 `DSU Night`。**语法高亮**的颜色经由此调色板映射。
_Avoid_: 主题（本项目的"主题"包含四层，不单指配色）

**白天主题（Day）**:
暖白底版主题：底板 `#e5e3df`、墨字 `#0a0a0a`、强调橙 `#ff7500`、故障红 `#ff3b30`、故障蓝 `#2971b8`。与 **DSU 风格**的 light 色板对应。
_Avoid_: light 主题、白色主题

**黑夜主题（Night）**:
深色底版主题：底板 `#0b0b0c`、白字 `#f2f1ee`、强调橙 `#ff7500`（不变）、故障红蓝不变。与 **DSU 风格**的 dark 色板对应。
_Avoid_: dark 主题、黑色主题

**启动横幅（Banner）**:
每次启动终端时打印的开机界面风格静态版式：品牌行（DEEPSEEK / SYNTHESIZE INTELLIGENCE / HARNESS OS）加状态行（REV · 时钟 · 日期）。零延迟、无动画。
_Avoid_: 启动画面、开机动画（那些属于 dsh-startup-screen 插件本身）

**提示符（Prompt）**:
PowerShell 输入行前的 PS1 版式，随**主题**切换配色。

**语法高亮（Syntax highlighting）**:
PSReadLine 对命令、参数、字符串等 token 的着色。受 16 个 ConsoleColor 名字限制，实际显示色由**终端配色方案**的调色板决定，因此切换配色方案即完成高亮换肤。

**主题切换命令（Theme switch command）**:
两条命令 `/day` 与 `/night`，把当前**主题**切到对应的**白天主题**或**黑夜主题**，并写入**主题状态文件**。

**CLI 索引树（CLI index tree）**:
命令 `/showcli` 展示的、按功能分组的常用命令行索引：交互下钻（顶层 CLI INDEX 编号进组、`b` 返回、`q` 退出、命令名看详情、`/show<命令名>` 进子树）。收录"可脱离鼠标"的精选 CLI（开发工具、系统管理、文件操作、GUI 快捷启动四组，加 DSU Theme 组），有子命令的工具（如 git）另挂**子命令子树（Subcommand subtree）**，叶子带完整用法。界面语言为英文，命令功能说明为中文。索引数据静态存放于 `data/cli-index.psd1`，由 `tools/build-cli-index.ps1` 内的清单生成。
_Avoid_: 命令大全、命令手册

**子命令子树（Subcommand subtree）**:
挂在顶层命令之下的三层结构：命令 → 操作分类 → 子命令叶子（每个叶子带 `Usage` 用法模板、`Example` 示例与中文说明）。通过 `/show<命令名>` 进入，如 git 的 `Repository setup`、`Sync pull/push` 等分类。
_Avoid_: 子命令列表、用法页

**主题状态文件（Theme state file）**:
记录"用户上次选择的主题"的持久化文件，新会话启动时读取它决定初始**主题**。首次使用时默认为**白天主题**。

**粒子背景（Particle background）**:
Windows Terminal 的动画 GIF 背景（`backgroundImage`），六档物理预设（calm/wind/vortex/gravity/rain/burst）由 `/calm`、`/wind` 等斜杠命令切换，参数写死在 `tools/make-particles.py`；GIF 颜色跟随当前**主题**（主题切换时经钩子重挂对应色板）。当前档记于 `~/.ps-particles.json`。
_Avoid_: 屏保、背景动画（指终端内的实时画布方案，已被否决）

**DSU 风格（DSU style）**:
取自 `dsh-startup-screen` 的视觉风格：暖白纸底与深色反相双色板、橙色强调、故障红蓝点缀、宽字距等宽英文版式。终端内以 ANSI 真彩色与字符间空格近似复现。
_Avoid_: 原版启动画面（那是 DOM/CSS 动画插件，本项目只取风格参数与文案）
