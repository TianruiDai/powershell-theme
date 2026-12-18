# Windows PowerShell 主题项目

把本机 Windows PowerShell 5.1（宿主为 Windows Terminal）的终端外观，改造成 **deepcode** 夜间界面：
普通 PowerShell 保持系统默认外观；输入 `deepcode` 进入 Claude Code 风格的界面，
带官方 DeepSeek 鲸鱼像素欢迎页、全屏粒子背景、`/showcli` 命令行索引树与 `/ask` 问答。

## Language

**主题（Theme）**:
一套完整的 PowerShell 终端外观，由 **终端配色方案**、**启动横幅**、**提示符**、**语法高亮** 组成。
本项目只提供 deepcode 界面的 night-only 暖黑配色；旧的 DSU 自动启动皮肤已卸载。
_Avoid_: 皮肤、双主题、配色方案（单独指配色时用"终端配色方案"）

**终端配色方案（Color scheme）**:
Windows Terminal 的配色定义：背景色、前景色与 16 色调色板。
deepcode 界面进入时经 OSC 推送自己的 16 色调色板，`/exit` 重置回终端默认配色；普通 PowerShell 不套用自定义配色方案。
**语法高亮**的颜色经由此调色板映射。
_Avoid_: 主题（本项目的"主题"包含四层，不单指配色）

**黑夜主题（Night）**:
deepcode 界面的暖黑配色：底板 `#262624`、字 `#F0EEE6`、强调珊瑚 `#D97757`、鲸鱼蓝 `#4D6BFE`。
_Avoid_: dark 主题、黑色主题；`DSU Night` / `DSU Day` 均已移除

**deepcode 界面（deepcode interface）**:
输入 `deepcode` 进入的 Claude Code 风格界面：清屏后显示**鲸鱼欢迎页**，提示符变为 `deepcode > `，
普通 PowerShell 命令照常可用；提供 `/calm` 等粒子命令、`/showcli`、`/ask`、`/model`、`/help`、`/exit`，
输入行为空时按 `Esc` 清屏重画欢迎页。`/exit` 恢复普通 PowerShell 默认提示符与终端配色。
_Avoid_: 皮肤模式（口语可用，文档统一用 deepcode 界面）

**鲸鱼欢迎页（Whale welcome page）**:
deepcode 界面的静态版式：左侧是官方 DeepSeek 鲸鱼图标（`#4D6BFE`）的 32×24 像素掩码，以半块字符透明渲染；
右侧依次是 `D E E P S E E K` / `SYNTHESIZE INTELLIGENCE` / `H A R N E S S   O S`、
`AUTHORIZATION · REV 0.1.0`、`/help`、`/calm`、`/showcli`、`/ask`、`/exit` 与 `Esc` 提示。

**启动横幅（Banner）**:
DSU 风格的开机界面静态版式（品牌行 + 状态行）。作为函数保留在 `src/dsu-theme.ps1` 中，
profile 不再自动调用；deepcode 界面的**鲸鱼欢迎页**取代它作为实际横幅。
_Avoid_: 启动画面、开机动画（那些属于 dsh-startup-screen 插件本身）

**提示符（Prompt）**:
普通 PowerShell 下是系统默认提示符；deepcode 界面下是 `deepcode > `。

**语法高亮（Syntax highlighting）**:
PSReadLine 对命令、参数、字符串等 token 的着色。受 16 个 ConsoleColor 名字限制，
普通 PowerShell 下使用终端默认配色；deepcode 界面下使用自带的暖黑 16 色调色板。

**CLI 索引树（CLI index tree）**:
命令 `/showcli` 展示的、按功能分组的常用命令行索引：交互下钻（顶层 CLI INDEX 编号进组、`b` 返回、`q` 退出、
命令名看详情、`/show<命令名>` 进子树）。收录脱离鼠标精选 CLI（DEV TOOLS、SYSTEM、FILES、LAUNCHERS）
与 `DEEPCODE` 组（deepcode 自带命令），有子命令的工具（如 git）另挂**子命令子树（Subcommand subtree）**。
界面语言为英文，命令功能说明为中文。索引数据静态存放于 `data/cli-index.psd1`，由 `tools/build-cli-index.ps1` 内的清单生成。
_Avoid_: 命令大全、命令手册；旧的 `DSU Theme` 组已删除。

**子命令子树（Subcommand subtree）**:
挂在顶层命令之下的三层结构：命令 → 操作分类 → 子命令叶子（每个叶子带 `Usage` 用法模板、`Example` 示例与中文说明）。
通过 `/show<命令名>` 进入，如 git 的 `Repository setup`、`Sync pull/push` 等分类。
_Avoid_: 子命令列表、用法页

**粒子背景（Particle background）**:
Windows Terminal 的动画 GIF 背景（`backgroundImage`，`backgroundImageStretchMode: uniformToFill`，透明度 0.5），
物理预设（calm/wind/vortex/gravity/rain/burst）由 `/calm`、`/wind` 等斜杠命令切换，
参数写死在 `tools/make-particles.py`；GIF 为 night 色板（`assets/particles/particles-night-*.gif`）。
当前档记于 `~/.ps-particles.json`。
_Avoid_: 屏保、背景动画（指终端内的实时画布方案，已被否决）

**deeplazy**:
`/ask` 调用的 DeepSeek API 助手身份（system prompt）。默认模型 `deepseek-flash`（DeepSeek-V4.1-Flash-1214）、
推理强度 `medium`、开启 thinking；对话历史保存在内存中，`/ask /new` 清空。
需要通过 `$env:DEEPSEEK_API_KEY` 提供 `platform.deepseek.com` 的开放平台 API key。

**DSU 风格（DSU style）**:
取自 `dsh-startup-screen` 的视觉风格：深色底版、橙色强调、故障红蓝点缀、宽字距等宽英文版式。
终端内以 ANSI 真彩色与字符间空格近似复现；旧的 DSU 自动启动皮肤已卸载，相关配色工具保留供 deepcode / particles 复用。
_Avoid_: 原版启动画面（那是 DOM/CSS 动画插件，本项目只取风格参数与文案）
