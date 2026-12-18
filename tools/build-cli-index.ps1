# Build the CLI index data file from the curated inventory below.
# Each entry is validated against this machine's Get-Command; a missing
# command throws. Run without arguments to write data/cli-index.psd1.
# To add or drop a command: edit the inventory table, then rerun this script.

$ErrorActionPreference = 'Stop'

$inventory = [ordered]@{
    'DEV TOOLS' = @(
        @{ Cmd = 'git';      Desc = '版本控制：管理代码仓库与提交' }
        @{ Cmd = 'winget';   Desc = '命令行安装或卸载软件包' }
        @{ Cmd = 'conda';    Desc = '管理 Python 环境与包' }
        @{ Cmd = 'ssh';      Desc = '远程登录服务器'; Usage = @('ssh <user>@<host>', 'ssh -p <port> <user>@<host>'); Example = @('ssh matri@192.168.1.5', 'ssh -p 2222 matri@server') }
        @{ Cmd = 'scp';      Desc = '在本地与服务器之间传文件'; Usage = @('scp <file> user@host:<path>', 'scp user@host:<path> <local>', 'scp -r <dir> user@host:<path>'); Example = @('scp report.pdf matri@192.168.1.5:~/docs', 'scp matri@192.168.1.5:~/data.csv .', 'scp -r project/ matri@192.168.1.5:~/backup') }
        @{ Cmd = 'node';     Desc = '运行 JavaScript 程序'; Usage = @('node <script.js>', 'node -e "<code>"'); Example = @('node app.js', 'node -e "console.log(1+1)"') }
        @{ Cmd = 'npm';      Desc = '安装与管理 Node.js 包' }
        @{ Cmd = 'pnpm';     Desc = '高效的 Node.js 包管理器' }
        @{ Cmd = 'python';   Desc = '运行 Python 解释器'; Usage = @('python <script.py>', 'python -m <module>'); Example = @('python train.py', 'python -m pip list') }
        @{ Cmd = 'pip';      Desc = '安装与管理 Python 包' }
        @{ Cmd = 'tar';      Desc = '打包或解压归档文件'; Usage = @('tar -xf <archive>', 'tar -czf <archive> <dir>', 'tar -tf <archive>'); Example = @('tar -xf backup.tar', 'tar -czf backup.tar.gz project/', 'tar -tf backup.tar') }
    )
    'SYSTEM' = @(
        @{ Cmd = 'tasklist';   Desc = '列出正在运行的进程'; Usage = @('tasklist', 'tasklist /fi "IMAGENAME eq <name>"'); Example = @('tasklist', 'tasklist /fi "IMAGENAME eq python.exe"') }
        @{ Cmd = 'taskkill';   Desc = '按名字或 PID 结束进程'; Usage = @('taskkill /pid <pid> /f', 'taskkill /im <name> /f'); Example = @('taskkill /pid 4321 /f', 'taskkill /im notepad.exe /f') }
        @{ Cmd = 'shutdown';   Desc = '关机、重启或注销'; Usage = @('shutdown /s /t <sec>', 'shutdown /r /t <sec>', 'shutdown /a'); Example = @('shutdown /s /t 60', 'shutdown /r /t 0', 'shutdown /a') }
        @{ Cmd = 'ipconfig';   Desc = '查看网络适配器信息'; Usage = @('ipconfig', 'ipconfig /all', 'ipconfig /flushdns'); Example = @('ipconfig', 'ipconfig /all', 'ipconfig /flushdns') }
        @{ Cmd = 'ping';       Desc = '测试到主机的连通性'; Usage = @('ping <host>', 'ping -t <host>'); Example = @('ping 192.168.1.1', 'ping -t baidu.com') }
        @{ Cmd = 'tracert';    Desc = '追踪到达主机的路由'; Usage = @('tracert <host>'); Example = @('tracert baidu.com') }
        @{ Cmd = 'nslookup';   Desc = '查询域名解析结果'; Usage = @('nslookup <domain>'); Example = @('nslookup example.com') }
        @{ Cmd = 'netsh';      Desc = '配置网络、防火墙等' }
        @{ Cmd = 'powercfg';   Desc = '管理电源计划与休眠'; Usage = @('powercfg /batteryreport', 'powercfg /hibernate on|off', 'powercfg /a'); Example = @('powercfg /batteryreport', 'powercfg /hibernate off', 'powercfg /a') }
        @{ Cmd = 'systeminfo'; Desc = '查看系统硬件软件概况'; Usage = @('systeminfo'); Example = @('systeminfo') }
        @{ Cmd = 'schtasks';   Desc = '创建或查看计划任务'; Usage = @('schtasks /query', 'schtasks /create /tn <name> /tr <cmd> /sc <schedule>'); Example = @('schtasks /query', 'schtasks /create /tn BackUp /tr "C:\backup.bat" /sc daily') }
        @{ Cmd = 'setx';       Desc = '永久设置用户环境变量'; Usage = @('setx <var> <value>'); Example = @('setx PATH "%PATH%;C:\tools"') }
        @{ Cmd = 'whoami';     Desc = '显示当前用户身份'; Usage = @('whoami', 'whoami /groups'); Example = @('whoami', 'whoami /groups') }
        @{ Cmd = 'clip';       Desc = '把输出复制到剪贴板'; Usage = @('<command> | clip', 'clip < <file>'); Example = @('Get-ChildItem | clip', 'clip < notes.txt') }
    )
    'FILES' = @(
        @{ Cmd = 'robocopy'; Desc = '强大的文件复制与同步'; Usage = @('robocopy <src> <dst> [files]', 'robocopy <src> <dst> /MIR'); Example = @('robocopy D:\data E:\backup', 'robocopy D:\data E:\backup /MIR') }
        @{ Cmd = 'xcopy';    Desc = '复制文件与目录树'; Usage = @('xcopy <src> <dst> /s /e'); Example = @('xcopy D:\data E:\backup /s /e') }
        @{ Cmd = 'findstr';  Desc = '在文本中搜索字符串'; Usage = @('findstr "<pattern>" <file>', 'findstr /s /i "<pattern>" *'); Example = @('findstr "error" app.log', 'findstr /s /i "todo" *.py') }
        @{ Cmd = 'attrib';   Desc = '查看或修改文件属性'; Usage = @('attrib <file>', 'attrib +r <file>'); Example = @('attrib notes.txt', 'attrib +r important.txt') }
        @{ Cmd = 'cipher';   Desc = '加密或擦除磁盘数据'; Usage = @('cipher /c <file>', 'cipher /w:<dir>'); Example = @('cipher /c secret.docx', 'cipher /w:C:\') }
        @{ Cmd = 'subst';    Desc = '把路径映射成盘符'; Usage = @('subst <drive>: <path>', 'subst <drive>: /d'); Example = @('subst X: C:\projects', 'subst X: /d') }
        @{ Cmd = 'fsutil';   Desc = '文件系统高级管理'; Usage = @('fsutil fsinfo drives', 'fsutil behavior query disable8dot3'); Example = @('fsutil fsinfo drives', 'fsutil behavior query disable8dot3') }
        @{ Cmd = 'tree';     Desc = '以树状图显示目录结构'; Usage = @('tree [dir] [/f]'); Example = @('tree C:\projects /f') }
    )
    'LAUNCHERS' = @(
        @{ Cmd = 'notepad';       Desc = '打开记事本'; Usage = @('notepad [<file>]'); Example = @('notepad notes.txt') }
        @{ Cmd = 'calc';          Desc = '打开计算器'; Usage = @('calc') }
        @{ Cmd = 'control';       Desc = '打开控制面板'; Usage = @('control [<cpl>]'); Example = @('control appwiz.cpl') }
        @{ Cmd = 'taskmgr';       Desc = '打开任务管理器'; Usage = @('taskmgr') }
        @{ Cmd = 'regedit';       Desc = '打开注册表编辑器'; Usage = @('regedit') }
        @{ Cmd = 'devmgmt.msc';   Desc = '打开设备管理器'; Usage = @('devmgmt.msc') }
        @{ Cmd = 'services.msc';  Desc = '打开服务管理'; Usage = @('services.msc') }
        @{ Cmd = 'eventvwr';      Desc = '打开事件查看器'; Usage = @('eventvwr') }
        @{ Cmd = 'diskmgmt.msc';  Desc = '打开磁盘管理'; Usage = @('diskmgmt.msc') }
        @{ Cmd = 'compmgmt.msc';  Desc = '打开计算机管理'; Usage = @('compmgmt.msc') }
        @{ Cmd = 'mspaint';       Desc = '打开画图'; Usage = @('mspaint [<file>]'); Example = @('mspaint logo.png') }
        @{ Cmd = 'explorer';      Desc = '打开资源管理器'; Usage = @('explorer [<path>]'); Example = @('explorer .') }
        @{ Cmd = 'cleanmgr';      Desc = '打开磁盘清理'; Usage = @('cleanmgr /d <drive>'); Example = @('cleanmgr /d C:') }
        @{ Cmd = 'perfmon';       Desc = '打开性能监视器'; Usage = @('perfmon /report'); Example = @('perfmon /report') }
        @{ Cmd = 'resmon';        Desc = '打开资源监视器'; Usage = @('resmon') }
        @{ Cmd = 'dxdiag';        Desc = '打开 DirectX 诊断'; Usage = @('dxdiag /t <file>'); Example = @('dxdiag /t report.txt') }
        @{ Cmd = 'msinfo32';      Desc = '打开系统信息'; Usage = @('msinfo32 /report <path>'); Example = @('msinfo32 /report C:\info.txt') }
    )
    # Internal deepcode commands (defined by src\deepcode.ps1 / src\particles.ps1);
    # not validated against Get-Command because they only exist once the profile loads.
    'DEEPCODE' = @(
        @{ Cmd = 'deepcode'; Desc = '进入 deepcode 界面（皮肤模式）'; Usage = @('deepcode'); Example = @('deepcode') }
        @{ Cmd = '/calm'; Desc = '切换粒子背景为 calm（平静）预设'; Usage = @('/calm'); Example = @('/calm') }
        @{ Cmd = '/wind'; Desc = '切换粒子背景为 wind（微风）预设'; Usage = @('/wind'); Example = @('/wind') }
        @{ Cmd = '/vortex'; Desc = '切换粒子背景为 vortex（漩涡）预设'; Usage = @('/vortex'); Example = @('/vortex') }
        @{ Cmd = '/gravity'; Desc = '切换粒子背景为 gravity（重力）预设'; Usage = @('/gravity'); Example = @('/gravity') }
        @{ Cmd = '/rain'; Desc = '切换粒子背景为 rain（雨）预设'; Usage = @('/rain'); Example = @('/rain') }
        @{ Cmd = '/burst'; Desc = '切换粒子背景为 burst（爆发）预设'; Usage = @('/burst'); Example = @('/burst') }
        @{ Cmd = '/ask'; Desc = '向 deeplazy（DeepSeek API）提问，需先设置 DEEPSEEK_API_KEY'; Usage = @('/ask <question>', '/ask /new'); Example = @('/ask who are you?', '/ask /new') }
        @{ Cmd = '/model'; Desc = '选择模型与推理强度（flash-1214 / v4-pro × low~max）'; Usage = @('/model', '/model <1-8>', '/model <flash|pro> <effort>'); Example = @('/model', '/model flash high', '/model pro medium') }
        @{ Cmd = '/showcli'; Desc = '展示命令行索引树'; Usage = @('/showcli', '/showcli <command>', '/showcli /show<command>'); Example = @('/showcli', '/showcli /ask', '/showcli /showgit') }
        @{ Cmd = '/help'; Desc = '显示 deepcode 命令帮助'; Usage = @('/help'); Example = @('/help') }
        @{ Cmd = '/exit'; Desc = '退出 deepcode，恢复普通 PowerShell 皮肤'; Usage = @('/exit'); Example = @('/exit') }
    )
}

# --- subcommand subtrees (curated, keyed by top-level command name) ---
$subtrees = @{
    'git' = @{
        'Repository setup' = @(
            @{ Cmd = 'init';   Desc = '在当前目录初始化 Git 仓库'; Usage = 'git init [dir]';           Example = 'git init my-project' }
            @{ Cmd = 'clone';  Desc = '克隆远程仓库到本地';        Usage = 'git clone <url> [dir]';    Example = 'git clone https://github.com/x/y.git' }
        )
        'Sync pull/push' = @(
            @{ Cmd = 'pull';   Desc = '拉取远程更新并合并到当前分支'; Usage = 'git pull [remote] [branch]';  Example = 'git pull origin main' }
            @{ Cmd = 'push';   Desc = '把本地提交推送到远程仓库';     Usage = 'git push [remote] [branch]';  Example = 'git push origin main' }
            @{ Cmd = 'fetch';  Desc = '拉取远程更新但不合并';         Usage = 'git fetch [remote]';          Example = 'git fetch origin' }
            @{ Cmd = 'remote'; Desc = '查看或管理远程仓库地址';       Usage = 'git remote [-v]';             Example = 'git remote -v' }
        )
        'Commit & staging' = @(
            @{ Cmd = 'add';     Desc = '把改动加入暂存区';        Usage = 'git add <file|dir>';              Example = 'git add .' }
            @{ Cmd = 'commit';  Desc = '提交暂存区的改动';        Usage = 'git commit -m "message"';         Example = 'git commit -m "fix bug"' }
            @{ Cmd = 'status';  Desc = '查看工作区与暂存区状态';  Usage = 'git status';                       Example = 'git status' }
            @{ Cmd = 'diff';    Desc = '查看未暂存的改动';        Usage = 'git diff [file]';                 Example = 'git diff src/main.ps1' }
            @{ Cmd = 'reset';   Desc = '回退提交或改动';          Usage = 'git reset [--soft|--hard] <commit>'; Example = 'git reset --hard HEAD~1' }
            @{ Cmd = 'restore'; Desc = '撤销工作区的改动';        Usage = 'git restore <file>';              Example = 'git restore .' }
        )
        'Branching' = @(
            @{ Cmd = 'branch';   Desc = '列出、创建或删除分支';  Usage = 'git branch [-a|-d <name>]';   Example = 'git branch -d old-feature' }
            @{ Cmd = 'checkout'; Desc = '切换分支或恢复文件';    Usage = 'git checkout <branch>';      Example = 'git checkout main' }
            @{ Cmd = 'switch';   Desc = '切换分支（新版推荐）';  Usage = 'git switch <branch>';        Example = 'git switch -c new-feature' }
            @{ Cmd = 'merge';    Desc = '把指定分支合并到当前分支'; Usage = 'git merge <branch>';     Example = 'git merge feature-x' }
            @{ Cmd = 'rebase';   Desc = '把当前分支变基到指定分支'; Usage = 'git rebase <branch>';    Example = 'git rebase main' }
            @{ Cmd = 'stash';    Desc = '暂存当前改动或恢复';    Usage = 'git stash [pop|list]';        Example = 'git stash pop' }
        )
        'History' = @(
            @{ Cmd = 'log';    Desc = '查看提交历史';            Usage = 'git log [--oneline --graph]'; Example = 'git log --oneline --graph' }
            @{ Cmd = 'show';   Desc = '查看某次提交的详细内容';  Usage = 'git show <commit>';           Example = 'git show HEAD' }
            @{ Cmd = 'blame';  Desc = '查看文件每行的修改者';    Usage = 'git blame <file>';            Example = 'git blame src/main.ps1' }
            @{ Cmd = 'reflog'; Desc = '查看所有 HEAD 变更记录';  Usage = 'git reflog';                  Example = 'git reflog' }
        )
        'Tags & config' = @(
            @{ Cmd = 'tag';    Desc = '创建或列出标签';          Usage = 'git tag [-a <name>]';         Example = 'git tag -a v1.0 -m "release"' }
            @{ Cmd = 'config'; Desc = '查看或设置 Git 配置';     Usage = 'git config [--global] <key>';  Example = 'git config --global user.name' }
        )
    }
    'conda' = @{
        'Environment' = @(
            @{ Cmd = 'create';     Desc = '创建新的虚拟环境';        Usage = 'conda create -n <name> [python=3.11]'; Example = 'conda create -n myenv python=3.11' }
            @{ Cmd = 'activate';   Desc = '激活指定环境';            Usage = 'conda activate <env>';                Example = 'conda activate myenv' }
            @{ Cmd = 'deactivate'; Desc = '退出当前环境';            Usage = 'conda deactivate';                    Example = 'conda deactivate' }
            @{ Cmd = 'remove';     Desc = '删除环境';                Usage = 'conda remove -n <name> --all';        Example = 'conda remove -n myenv --all' }
        )
        'Packages' = @(
            @{ Cmd = 'install'; Desc = '安装包到当前环境';   Usage = 'conda install <pkg>';      Example = 'conda install numpy' }
            @{ Cmd = 'list';    Desc = '列出已安装的包';     Usage = 'conda list';                Example = 'conda list' }
            @{ Cmd = 'update';  Desc = '更新指定包或环境';   Usage = 'conda update <pkg>';        Example = 'conda update conda' }
            @{ Cmd = 'search';  Desc = '搜索可用包';         Usage = 'conda search <pkg>';        Example = 'conda search pytorch' }
        )
        'Info' = @(
            @{ Cmd = 'env list'; Desc = '列出所有环境';        Usage = 'conda env list';            Example = 'conda env list' }
            @{ Cmd = 'info';     Desc = '查看 conda 配置信息'; Usage = 'conda info';                Example = 'conda info' }
        )
    }
    'npm' = @{
        'Project setup' = @(
            @{ Cmd = 'init'; Desc = '初始化 package.json';   Usage = 'npm init [-y]';          Example = 'npm init -y' }
        )
        'Packages' = @(
            @{ Cmd = 'install';   Desc = '安装依赖包';        Usage = 'npm install [<pkg>]';    Example = 'npm install express' }
            @{ Cmd = 'uninstall'; Desc = '卸载依赖包';        Usage = 'npm uninstall <pkg>';    Example = 'npm uninstall express' }
            @{ Cmd = 'update';    Desc = '更新依赖包';        Usage = 'npm update [<pkg>]';     Example = 'npm update' }
            @{ Cmd = 'list';      Desc = '列出已安装的包';    Usage = 'npm list [--depth 0]';   Example = 'npm list --depth 0' }
            @{ Cmd = 'audit';     Desc = '检查依赖安全漏洞';  Usage = 'npm audit [fix]';        Example = 'npm audit fix' }
        )
        'Scripts' = @(
            @{ Cmd = 'run'; Desc = '运行 package.json 脚本';  Usage = 'npm run <script>';       Example = 'npm run dev' }
        )
    }
    'pnpm' = @{
        'Packages & scripts' = @(
            @{ Cmd = 'install'; Desc = '安装项目依赖';        Usage = 'pnpm install';            Example = 'pnpm install' }
            @{ Cmd = 'add';     Desc = '添加依赖包';          Usage = 'pnpm add <pkg>';          Example = 'pnpm add express' }
            @{ Cmd = 'remove';  Desc = '移除依赖包';          Usage = 'pnpm remove <pkg>';       Example = 'pnpm remove express' }
            @{ Cmd = 'update';  Desc = '更新依赖包';          Usage = 'pnpm update [<pkg>]';     Example = 'pnpm update' }
            @{ Cmd = 'run';     Desc = '运行 package.json 脚本'; Usage = 'pnpm run <script>';    Example = 'pnpm run dev' }
        )
    }
    'pip' = @{
        'Packages' = @(
            @{ Cmd = 'install';   Desc = '安装 Python 包';     Usage = 'pip install <pkg>';              Example = 'pip install requests' }
            @{ Cmd = 'list';      Desc = '列出已安装的包';     Usage = 'pip list';                        Example = 'pip list' }
            @{ Cmd = 'uninstall'; Desc = '卸载 Python 包';     Usage = 'pip uninstall <pkg>';             Example = 'pip uninstall requests' }
            @{ Cmd = 'show';      Desc = '查看包详细信息';     Usage = 'pip show <pkg>';                  Example = 'pip show requests' }
            @{ Cmd = 'freeze';    Desc = '导出依赖清单';       Usage = 'pip freeze [> requirements.txt]';  Example = 'pip freeze > requirements.txt' }
        )
    }
    'winget' = @{
        'Packages' = @(
            @{ Cmd = 'search';    Desc = '搜索软件包';         Usage = 'winget search <query>';    Example = 'winget search vscode' }
            @{ Cmd = 'install';   Desc = '安装软件';           Usage = 'winget install <pkg>';     Example = 'winget install Microsoft.VisualStudioCode' }
            @{ Cmd = 'uninstall'; Desc = '卸载软件';           Usage = 'winget uninstall <pkg>';   Example = 'winget uninstall Microsoft.VisualStudioCode' }
            @{ Cmd = 'upgrade';   Desc = '升级已装软件';       Usage = 'winget upgrade [--all]';    Example = 'winget upgrade --all' }
            @{ Cmd = 'list';      Desc = '列出已装软件';       Usage = 'winget list';               Example = 'winget list' }
        )
    }
    'netsh' = @{
        'Firewall' = @(
            @{ Cmd = 'advfirewall show allprofiles state';  Desc = '查看防火墙状态';         Usage = 'netsh advfirewall show allprofiles state';       Example = 'netsh advfirewall show allprofiles state' }
            @{ Cmd = 'advfirewall set allprofiles state off'; Desc = '关闭所有配置文件防火墙'; Usage = 'netsh advfirewall set allprofiles state off';    Example = 'netsh advfirewall set allprofiles state off' }
        )
        'IP config' = @(
            @{ Cmd = 'interface ip show config';  Desc = '查看 IP 配置';    Usage = 'netsh interface ip show config';                Example = 'netsh interface ip show config' }
            @{ Cmd = 'interface ip set address static'; Desc = '设置静态 IP'; Usage = 'netsh interface ip set address name="<if>" static <ip> <mask> <gw>'; Example = 'netsh interface ip set address name="Ethernet" static 192.168.1.10 255.255.255.0 192.168.1.1' }
            @{ Cmd = 'interface ip set address dhcp';   Desc = '改回自动获取 IP'; Usage = 'netsh interface ip set address name="<if>" dhcp'; Example = 'netsh interface ip set address name="Ethernet" dhcp' }
        )
        'Reset' = @(
            @{ Cmd = 'winsock reset';  Desc = '重置 Winsock 目录';  Usage = 'netsh winsock reset';       Example = 'netsh winsock reset' }
            @{ Cmd = 'int ip reset';   Desc = '重置 TCP/IP 协议栈'; Usage = 'netsh int ip reset';        Example = 'netsh int ip reset' }
        )
        'WLAN' = @(
            @{ Cmd = 'wlan show profiles';   Desc = '查看已保存的 WiFi';   Usage = 'netsh wlan show profiles';          Example = 'netsh wlan show profiles' }
            @{ Cmd = 'wlan show interfaces'; Desc = '查看无线接口状态';    Usage = 'netsh wlan show interfaces';        Example = 'netsh wlan show interfaces' }
        )
    }
}

# --- validate every command exists on this machine ---
$missing = @()
foreach ($group in $inventory.Keys) {
    if ($group -eq 'DEEPCODE') { continue }
    foreach ($entry in $inventory[$group]) {
        if (-not (Get-Command $entry.Cmd -ErrorAction SilentlyContinue)) {
            $missing += ($group + ' / ' + $entry.Cmd)
        }
    }
}
if ($missing.Count -gt 0) {
    throw ("Commands not found on this machine:`n  " + ($missing -join "`n  "))
}

# --- emit data/cli-index.psd1 ---
$outPath = Join-Path $PSScriptRoot '..\data\cli-index.psd1'
$sb = New-Object System.Text.StringBuilder
[void]$sb.AppendLine('@{')
$count = 0
foreach ($group in $inventory.Keys) {
    [void]$sb.AppendLine("    '$group' = @(")
    foreach ($entry in $inventory[$group]) {
        $desc = ([string]$entry.Desc) -replace "'", "''"
        $cmd = ([string]$entry.Cmd) -replace "'", "''"
        $line = "        @{ Cmd = '$cmd'; Desc = '$desc'"
        if ($entry.ContainsKey('Usage')) {
            $usageArr = @($entry.Usage) | ForEach-Object { ([string]$_) -replace "'", "''" }
            $line += "; Usage = @('" + ($usageArr -join "', '") + "')"
            if ($entry.ContainsKey('Example') -and $entry.Example) {
                $exampleArr = @($entry.Example) | ForEach-Object { ([string]$_) -replace "'", "''" }
                $line += "; Example = @('" + ($exampleArr -join "', '") + "')"
            }
        }
        $line += ' }'
        [void]$sb.AppendLine($line)
        $count++
    }
    [void]$sb.AppendLine('    )')
}
[void]$sb.AppendLine("    'Subtrees' = @{")
foreach ($cmdName in $subtrees.Keys) {
    [void]$sb.AppendLine("        '$cmdName' = @{")
    foreach ($cat in $subtrees[$cmdName].Keys) {
        [void]$sb.AppendLine("            '$cat' = @(")
        foreach ($leaf in $subtrees[$cmdName][$cat]) {
            $leafCmd = ([string]$leaf.Cmd) -replace "'", "''"
            $desc = ([string]$leaf.Desc) -replace "'", "''"
            $usage = ([string]$leaf.Usage) -replace "'", "''"
            $example = ([string]$leaf.Example) -replace "'", "''"
            [void]$sb.AppendLine("                @{ Cmd = '$leafCmd'; Desc = '$desc'; Usage = '$usage'; Example = '$example' }")
        }
        [void]$sb.AppendLine('            )')
    }
    [void]$sb.AppendLine('        }')
}
[void]$sb.AppendLine('    }')
[void]$sb.AppendLine('}')

New-Item -ItemType Directory -Force -Path (Split-Path $outPath) | Out-Null
[System.IO.File]::WriteAllText($outPath, $sb.ToString(), (New-Object System.Text.UTF8Encoding($true)))
Write-Host "Wrote $outPath with $count curated commands + deepcode commands."
