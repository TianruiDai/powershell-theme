# PowerShell Theme — DSU Style

把本机 Windows PowerShell 5.1（Windows Terminal 宿主）的终端外观改造成取自
[dsh-startup-screen](https://github.com/6shenhonghong9/dsh-startup-screen) 的开机界面风格，
并以 `/day`、`/night` 两条命令在白天（暖白）/黑夜（深色）主题间切换。

## 用法

```powershell
/day      # 白天主题（暖白）
/night    # 黑夜主题（深色）
/showcli  # 命令行索引树
```

`/showcli` 用法（交互下钻，界面英文、命令说明中文）：

- `/showcli` — 进入 CLI INDEX：数字进组、`b` 返回、`q` 退出、敲命令名出详情、`/show<命令名>` 进入该命令的子命令子树
- `/showcli <命令名>` — 直接查看单条命令详情（大小写不敏感）
- `/showcli /show<命令名>` — 直接进入子命令子树（如 `/showcli /showgit`）

有子树的命令在详情页会提示 `Type /show<命令名> for its subcommand tree.`，目前共七棵、65 个叶子：`git`（24）、`conda`（10）、`netsh`（9）、`npm`（7）、`pnpm`/`pip`/`winget`（各 5）；叶子带完整用法（Usage 模板 + 示例 + 中文说明）。其余 43 条无子树命令的详情页直接内嵌示范用法块——每条 1–3 个模式，`Usage` 模板与缩进的 `Example` 成对显示；无参数的启动器（calc 等）只有 `Usage` 行。

索引数据在 [data/cli-index.psd1](data/cli-index.psd1)：53 条精心挑选的"脱离鼠标"常用 CLI，分五组（`DEV TOOLS` / `SYSTEM` / `FILES` / `LAUNCHERS` / `DSU Theme`），界面英文、命令说明中文。增删命令：编辑 [tools/build-cli-index.ps1](tools/build-cli-index.ps1) 里的清单表（脚本会校验**顶层清单**每条命令在本机真实存在；子树叶子是子命令用法数据，不在校验范围），再运行：

```powershell
.\tools\build-cli-index.ps1   # 校验清单 + 重新生成 data/cli-index.psd1
```

- 切换即时生效：prompt 与语法高亮立刻换色；Windows Terminal 的配色方案热重载，新标签页生效。
- 上次选择被记住（`~/.ps-theme.json`），下次启动沿用；首次默认白天。
- `TERM_THEME` 环境变量同步翻转（day→`light`，night→`dark`），Cursor CLI 等读取它的工具不受影响。

## 安装布局

| 文件 | 作用 |
|---|---|
| `src/dsu-theme.ps1` | 主题核心：色板、banner、prompt、高亮映射、切换函数 |
| `src/showcli.ps1` | CLI 索引树：`/showcli` 交互浏览、子树与示范用法 |
| `data/cli-index.psd1` | 索引数据：53 条顶层命令（43 条带示范用法）+ 7 棵子树 65 叶子 |
| `tools/build-cli-index.ps1` | 从清单与子树表重新生成索引数据（校验顶层命令存在） |
| `tools/check.ps1` | 一键检查链：恢复 BOM → 语法检查 → 两套 Pester |
| `tools/pre-commit.ps1` + `hooks/pre-commit` | 提交门：BOM 必带、`prototype/` 不进 main |
| `CODING_STANDARDS.md` | 评审用编码标准（运算符优先级、自动变量、测试隔离等） |
| `install.ps1` | 幂等安装器：写入 WT 配色方案、接线 profile、激活 hook（可重跑） |
| `tests/dsu-theme.Tests.ps1` | 主题 Pester 测试（跑 `tools/check.ps1` 看全绿） |
| `tests/showcli.Tests.ps1` | 索引树 Pester 测试（同上） |
| `GLOSSARY.md` | 项目术语表 |
| `~/.ps-theme.json` | 主题状态文件 |
| `...\Documents\WindowsPowerShell\Microsoft.PowerShell_profile.ps1` | 各一行 dot-source 到主题核心与索引树模块（install.ps1 追加式接线） |
| `...\Microsoft.WindowsTerminal_*\LocalState\settings.json` | 含 `DSU Day` / `DSU Night` 两个配色方案，defaults 指向当前主题 |

安装或重装：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1
```

脚本会先备份 `settings.json` 与 profile（`.bak-时间戳`），再写入两个配色方案并接线 profile；重复运行安全。

## 开发

```powershell
Set-ExecutionPolicy -Scope Process Bypass -Force   # 仅测试进程
.\tools\check.ps1   # 恢复 BOM → 语法检查 → 两套 Pester，一条命令全绿
```

提交前由 pre-commit hook 把关：任何 `.ps1`/`.psd1` 缺 UTF-8 BOM 会被拒；`main` 分支拒绝 `prototype/` 文件（原型提交到 `prototype/showcli` 分支）。评审规则见 [CODING_STANDARDS.md](CODING_STANDARDS.md)。

### 硬性约定：UTF-8 BOM

PowerShell 5.1 对**无 BOM** 的 UTF-8 `.ps1` 按系统代码页（GBK）解码，非 ASCII 字符会乱码、
甚至破坏语法（本项目的 `…` 曾吞掉相邻引号）。本仓库所有 `.ps1` 必须带 UTF-8 BOM；
`edit` 类工具重写后会丢 BOM，提交前跑 `tools/check.ps1` 自动修复（pre-commit hook 也会拦截）。

### 其他已知约束

- 语法高亮受 PSReadLine 2.0 的 16 色限制，真彩色通过两套 16 色调色板映射实现（见 `GLOSSARY.md`）。
- banner 与 prompt 使用 ANSI 24 位真彩色，仅在 Windows Terminal 的 ConPTY 下渲染；旧 conhost 不做保证。
- 终端没有 letter-spacing，宽字距以字符间空格近似。
- 函数名 `/day`、`/night` 在 PowerShell 5.1 实测可定义、可调用；在表达式/管道等上下文需写成 `& /day`。
- `Edit-DsuDefaultsScheme` 按行解析，只支持多行格式的 settings.json（Windows Terminal 自身写入的就是多行格式）。
- 受限宿主（如 DSH 终端以 AllSigned 级策略启动 PowerShell）会拦截未签名的主题模块；profile 第一行自动设进程级 Bypass 解围，只影响当前会话，不改系统策略。

## 备份

安装器每次运行都会对 `settings.json` 与 profile 留一份 `.bak-YYYYMMDD-HHmmss` 备份（位于原文件同目录）。
