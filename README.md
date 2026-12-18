<p align="center">
  <img src="./assets/readme/hero.svg" width="100%"
       alt="deepcode：Windows PowerShell 的 night-only 界面，带官方 DeepSeek 鲸鱼欢迎页、全屏粒子背景、/showcli 索引树与 /ask 问答">
</p>

给 Windows PowerShell 5.1（Windows Terminal 宿主）装上 **deepcode**：night-only 的终端界面——
官方 DeepSeek 鲸鱼像素欢迎页、Claude Code 风格暖黑配色、全屏粒子背景、键盘驱动的 `/showcli`
命令行索引树，以及走 DeepSeek API 的 `/ask` 问答与 `/model` 强度切换。
普通 PowerShell 保持系统默认外观（旧 DSU 皮肤已卸载）；输入 `deepcode` 才进入这套皮肤，`/exit` 回到默认外观。
界面语言英文、命令说明中文，全部配置由本仓库管理、git 留痕。

## 看效果

输入 `deepcode`，清屏进入鲸鱼欢迎页（左侧像素鲸鱼，右侧提示；提示符变成 `deepcode > `）：

```text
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

提示符随即回到 PowerShell，普通命令照常可用；`/showcli` 打开键盘驱动的 CLI 索引树（`DEEPCODE` 组含 deepcode 自带命令）：

```text
deepcode > /showcli
CLI INDEX
  1. DEEPCODE
  2. DEV TOOLS
  3. FILES
  4. LAUNCHERS
  5. SYSTEM

Number = group, command = detail, /show<command> = subtree, q = quit
```

带子命令的工具另挂**子命令子树**，每个叶子带 `Usage` 与 `Example`（详情页示例）：

```text
deepcode > /showcli /showgit
GIT
  1. Repository setup
  2. Sync pull/push
  ...
```

`/ask` 通过 DeepSeek API 问答，`/model` 用方向键切模型与推理强度：

```text
deepcode > /ask 你是谁
  deeplazy · flash-1214 · medium
  （DeepSeek 的回答）
```

粒子背景是 Windows Terminal 的 GIF 背景，`uniformToFill` 铺满窗口（透明度 0.5），物理预设可切换：

<p align="center">
  <img src="./assets/particles/particles-night-calm.gif" width="200" alt="/calm 无序运动"><img src="./assets/particles/particles-night-wind.gif" width="200" alt="/wind 疾风卷动"><img src="./assets/particles/particles-night-vortex.gif" width="200" alt="/vortex 双涡流"><img src="./assets/particles/particles-night-rain.gif" width="200" alt="/rain 密集下落">
</p>

<p align="center">`/calm` 无序运动　·　`/wind` 疾风卷动　·　`/vortex` 双涡流　·　`/rain` 密集下落</p>

## 快速开始

需要 Windows PowerShell 5.1 与 Windows Terminal（Windows 10/11 自带）。

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1   # 卸载旧 DSU 皮肤、接线 deepcode、激活 hook
. $PROFILE                                                           # 重载当前会话
deepcode                                                             # 进入 deepcode 界面
```

`install.ps1` 幂等可重跑，动手前自动备份 `settings.json` 与 profile。安装后普通 PowerShell 保持默认外观；
进入 `deepcode` 才切到暖黑界面，`/exit` 恢复默认提示符与终端配色。

## 命令速查

| 命令 | 作用 |
|---|---|
| `deepcode` | 进入 deepcode 界面：鲸鱼欢迎页 + `deepcode > ` 提示符（普通 PowerShell 命令照常可用） |
| `/calm` | 粒子背景：切换为 calm（另有 `/wind` `/vortex` `/gravity` `/rain` `/burst`） |
| `/showcli [command]` | CLI 索引树：数字进组、`b` 返回、`q` 退出、命令名看详情、`/show<命令>` 进子命令子树 |
| `/ask <question>` | 向 deeplazy 提问（需 `$env:DEEPSEEK_API_KEY`）；`/ask /new` 清空对话 |
| `/model` | 选模型与推理强度：`↑/↓` 移动、`Enter` 确认、`Esc` 取消；也支持 `/model 5`、`/model flash high` |
| `/help` | 完整英文命令参考 |
| `/exit` | 退出 deepcode，恢复普通 PowerShell 提示符与 night 调色板 |
| `Esc` | deepcode 模式下输入行为空时：清屏并重画欢迎页；输入行有文字时：默认 RevertLine |

## 细节

- **night only**：deepcode 界面用 Claude Code 风格暖黑配色（底 `#262624`、字 `#F0EEE6`、强调 `#D97757`、鲸鱼蓝 `#4D6BFE`），进入时经 OSC 实时重绘当前标签；`/exit` 发送 OSC 重置回到终端默认配色。普通 PowerShell 不再自动套用 DSU 配色。
- **鲸鱼欢迎页**：来自 Wikimedia Commons 的 DeepSeek 图标（`assets/deepcode/deepseek-icon.svg`）降采样为 32×24 像素掩码，以 `#4D6BFE` 半块字符透明渲染；`Esc` 欢迎页通过 PSReadLine 的 `Esc` 绑定实现，进入 deepcode 时注册、`/exit` 时还原。
- **/ask 与 /model**：先设置 `$env:DEEPSEEK_API_KEY = 'sk-...'`（`platform.deepseek.com` 开放平台 key）。默认模型 `deepseek-flash`（DeepSeek-V4.1-Flash-1214）、推理强度 `medium`、开启 thinking；对话历史存于内存；`$env:DEEPSEEK_BASE_URL` 可覆盖 API base。响应按 UTF-8 解码，key 自动去首尾空格与成对引号；401 时打印掩码 key、长度与 base URL。
- **粒子背景**：参数写死在 [tools/make-particles.py](tools/make-particles.py)（单一真相），GIF 为 night 色板；`/calm` 等命令按需挂载，当前预设记在 `~/.ps-particles.json`。
- **索引树**：数据在 [data/cli-index.psd1](data/cli-index.psd1)（唯一数据源），由 [tools/build-cli-index.ps1](tools/build-cli-index.ps1) 生成；`DEEPCODE` 组收录 deepcode 自带命令，其余精选 CLI 分 DEV TOOLS / SYSTEM / FILES / LAUNCHERS 组。

## 文件布局

| 文件 | 作用 |
|---|---|
| `src/dsu-theme.ps1` | 旧 DSU 主题模块：配色/OSC/设置文本工具（供 deepcode 与 particles 使用，不再自动启动） |
| `src/deepcode.ps1` | deepcode 界面：鲸鱼欢迎页、提示符、Esc、/help、/ask、/model、/exit |
| `src/showcli.ps1` | CLI 索引树：交互浏览、子树与示范用法 |
| `src/particles.ps1` | 粒子背景：斜杠命令、全屏挂载、状态文件 |
| `assets/deepcode/` | 鲸鱼像素掩码 `whale-pixel.txt` 与源 SVG |
| `assets/particles/` | night 粒子 GIF（由 `tools/make-particles.py` 生成） |
| `tools/make-particles.py` | 粒子 GIF 生成器（物理引擎 + 预设参数，单一真相） |
| `data/cli-index.psd1` | 索引数据：精选命令组 + DEEPCODE 组 + 子命令子树（唯一数据源） |
| `tools/build-cli-index.ps1` | 从清单与子树表重新生成索引数据 |
| `tools/check.ps1` | 一键检查链：恢复 BOM → 语法检查 → 密钥扫描 → 全部 Pester 套件 + SVG 检查 |
| `tools/secret-scan.ps1` | 密钥字面量扫描（`sk-…`、`DEEPSEEK_API_KEY` 赋值）；pre-commit 与 check.ps1 共用 |
| `tools/pre-commit.ps1` + `hooks/pre-commit` | 提交门：BOM 必带、`prototype/` 不进 main、密钥扫描 |
| `.github/workflows/check.yml` | CI：推送 / PR 时在 windows-latest 跑 `tools/check.ps1` |
| `CODING_STANDARDS.md` | 评审用编码标准 |
| `install.ps1` | 幂等安装器（备份、写配色、接线 profile、激活 hook） |
| `tests/*.Tests.ps1` | 主题、索引树、粒子、deepcode 测试（数量以 `tools/check.ps1` 全绿为准） |
| `GLOSSARY.md` | 项目术语表 |

## 开发

```powershell
Set-ExecutionPolicy -Scope Process Bypass -Force   # 仅测试进程
.\tools\check.ps1   # 恢复 BOM → 语法检查 → 全部 Pester 套件 + SVG 检查，一条命令全绿
```

提交前由 pre-commit hook 把关；评审规则见 [CODING_STANDARDS.md](CODING_STANDARDS.md)。所有 `.ps1`/`.psd1` 必须带 UTF-8 BOM——PowerShell 5.1 会把无 BOM 文件按 GBK 解码，非 ASCII 字符乱码甚至语法崩坏，`check.ps1` 自动修复。

## 已知约束

- 语法高亮受 PSReadLine 2.0 的 16 色限制；deepcode 界面进入时推自带的暖黑 16 色调色板，`/exit` 重置回终端默认配色。
- banner 与 prompt 用 ANSI 24 位真彩色，仅在 Windows Terminal 的 ConPTY 下渲染；旧 conhost 不保证。
- 终端没有 letter-spacing，宽字距以字符间空格近似。
- `/calm`、`/model`、`/exit` 等斜杠命令在表达式/管道上下文需写成 `& /calm`。
- 受限宿主（如 DSH 终端以 AllSigned 级策略启动 PowerShell）会拦未签名模块；profile 首行的进程级 Bypass 自动解围，不改系统策略。
- deepcode 的 `Esc` 欢迎页依赖 PSReadLine 的 `Esc` 键绑定；`/ask` 依赖 Windows PowerShell 5.1 自带的 `System.Net.Http.HttpClient`。
- 旧的 DSU 皮肤（`DSU Day`/`DSU Night` 配色、自动启动 banner/prompt、粒子自动挂载、`~/.ps-theme.json`）已卸载；普通 PowerShell 为默认外观，`deepcode` 界面是唯一的皮肤。

## 排障

- **没在窗口里设置 `$env:DEEPSEEK_API_KEY` 也能 `/ask`？** `/ask` 读取的是当前进程环境变量；如果 Windows **用户级**环境变量里已经存了 `DEEPSEEK_API_KEY`，新开的终端会自动继承它。查看 key 长度而不打印内容：

  ```powershell
  ([Environment]::GetEnvironmentVariable('DEEPSEEK_API_KEY', 'User')).Length
  ```

  想改回“每次会话手动设置”：

  ```powershell
  [Environment]::SetEnvironmentVariable('DEEPSEEK_API_KEY', $null, 'User')
  ```

  然后新开终端，按需设置 `$env:DEEPSEEK_API_KEY = 'sk-...'`。
- 不要把 key 写进脚本、提交到仓库或贴进日志/截图：仓库只引用 `$env:DEEPSEEK_API_KEY` 变量名，`tools/secret-scan.ps1` 与 pre-commit 会拦截 `sk-…` 形式的真实密钥字面量。

## 备份

安装器每次运行都会对 `settings.json` 与 profile 留 `.bak-YYYYMMDD-HHmmss` 备份（原文件同目录）。改动前另可手动：

```powershell
Copy-Item "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json" settings.json.manual-bak
```
