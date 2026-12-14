@{
    'Microsoft.PowerShell.Utility' = @(
        @{ Cmd = 'Add-Member'; Desc = '向对象添加自定义属性或方法' }
        @{ Cmd = 'Add-Type'; Desc = '向会话添加 .NET 类型定义' }
        @{ Cmd = 'Clear-Variable'; Desc = '清除变量的值' }
        @{ Cmd = 'Compare-Object'; Desc = '比较两组对象的差异' }
        @{ Cmd = 'ConvertFrom-Csv'; Desc = '将 CSV 字符串转换为对象' }
        @{ Cmd = 'ConvertFrom-Json'; Desc = '将 JSON 字符串转换为对象' }
        @{ Cmd = 'ConvertFrom-String'; Desc = '从字符串提取结构化属性' }
        @{ Cmd = 'ConvertFrom-StringData'; Desc = '将键值对文本转换为哈希表' }
        @{ Cmd = 'Convert-String'; Desc = '按示例格式转换字符串' }
        @{ Cmd = 'ConvertTo-Csv'; Desc = '将对象转换为 CSV 字符串' }
        @{ Cmd = 'ConvertTo-Html'; Desc = '将对象转换为 HTML 页面' }
        @{ Cmd = 'ConvertTo-Json'; Desc = '将对象转换为 JSON 字符串' }
        @{ Cmd = 'ConvertTo-Xml'; Desc = '将对象转换为 XML 表示' }
        @{ Cmd = 'Debug-Runspace'; Desc = '调试指定的运行空间' }
        @{ Cmd = 'Disable-PSBreakpoint'; Desc = '禁用断点' }
        @{ Cmd = 'Disable-RunspaceDebug'; Desc = '禁用运行空间调试' }
        @{ Cmd = 'Enable-PSBreakpoint'; Desc = '启用断点' }
        @{ Cmd = 'Enable-RunspaceDebug'; Desc = '启用运行空间调试' }
        @{ Cmd = 'Export-Alias'; Desc = '将别名导出到文件' }
        @{ Cmd = 'Export-Clixml'; Desc = '将对象导出为 CLIXML 文件' }
        @{ Cmd = 'Export-Csv'; Desc = '将对象导出为 CSV 文件' }
        @{ Cmd = 'Export-FormatData'; Desc = '将格式数据导出到文件' }
        @{ Cmd = 'Export-PSSession'; Desc = '将远程会话命令导出为模块' }
        @{ Cmd = 'Format-Custom'; Desc = '使用自定义视图格式化对象' }
        @{ Cmd = 'Format-List'; Desc = '以列表形式格式化输出' }
        @{ Cmd = 'Format-Table'; Desc = '以表格形式格式化输出' }
        @{ Cmd = 'Format-Wide'; Desc = '以单属性宽格式显示对象' }
        @{ Cmd = 'Get-Alias'; Desc = '获取当前会话中的别名' }
        @{ Cmd = 'Get-Culture'; Desc = '获取当前区域文化信息' }
        @{ Cmd = 'Get-Date'; Desc = '获取当前日期和时间' }
        @{ Cmd = 'Get-Event'; Desc = '获取事件队列中的事件' }
        @{ Cmd = 'Get-EventSubscriber'; Desc = '获取会话中的事件订阅者' }
        @{ Cmd = 'Get-FormatData'; Desc = '获取会话中的格式数据' }
        @{ Cmd = 'Get-Host'; Desc = '获取当前宿主程序对象' }
        @{ Cmd = 'Get-Member'; Desc = '获取对象的属性和方法' }
        @{ Cmd = 'Get-PSBreakpoint'; Desc = '获取会话中的断点' }
        @{ Cmd = 'Get-PSCallStack'; Desc = '显示当前的调用堆栈' }
        @{ Cmd = 'Get-Random'; Desc = '获取随机数或随机对象' }
        @{ Cmd = 'Get-Runspace'; Desc = '获取活动运行空间列表' }
        @{ Cmd = 'Get-RunspaceDebug'; Desc = '获取运行空间的调试配置' }
        @{ Cmd = 'Get-TraceSource'; Desc = '获取已注册的跟踪源' }
        @{ Cmd = 'Get-TypeData'; Desc = '获取会话的扩展类型数据' }
        @{ Cmd = 'Get-UICulture'; Desc = '获取当前 UI 区域文化' }
        @{ Cmd = 'Get-Unique'; Desc = '返回不重复的输入项' }
        @{ Cmd = 'Get-Variable'; Desc = '获取会话中的变量' }
        @{ Cmd = 'Group-Object'; Desc = '按属性值将对象分组' }
        @{ Cmd = 'Import-Alias'; Desc = '从文件导入别名列表' }
        @{ Cmd = 'Import-Clixml'; Desc = '从 CLIXML 文件还原对象' }
        @{ Cmd = 'Import-Csv'; Desc = '将 CSV 文件转换为对象' }
        @{ Cmd = 'Import-LocalizedData'; Desc = '导入本地化的资源数据' }
        @{ Cmd = 'Import-PSSession'; Desc = '将远程会话命令导入本机' }
        @{ Cmd = 'Invoke-Expression'; Desc = '在本地执行字符串命令' }
        @{ Cmd = 'Invoke-RestMethod'; Desc = '调用 REST API 并返回结果' }
        @{ Cmd = 'Invoke-WebRequest'; Desc = '发送 HTTP 请求获取响应' }
        @{ Cmd = 'Measure-Command'; Desc = '测量脚本块的运行时间' }
        @{ Cmd = 'Measure-Object'; Desc = '统计对象的数值属性' }
        @{ Cmd = 'New-Alias'; Desc = '创建新的命令别名' }
        @{ Cmd = 'New-Event'; Desc = '创建自定义事件' }
        @{ Cmd = 'New-Object'; Desc = '创建 .NET 或 COM 对象实例' }
        @{ Cmd = 'New-TimeSpan'; Desc = '创建时间间隔对象' }
        @{ Cmd = 'New-Variable'; Desc = '创建新的变量' }
        @{ Cmd = 'Out-File'; Desc = '将输出发送到文件' }
        @{ Cmd = 'Out-GridView'; Desc = '在表格窗口中显示输出' }
        @{ Cmd = 'Out-Printer'; Desc = '将输出发送到打印机' }
        @{ Cmd = 'Out-String'; Desc = '将输出转换为字符串' }
        @{ Cmd = 'Read-Host'; Desc = '从控制台读取用户输入' }
        @{ Cmd = 'Register-EngineEvent'; Desc = '订阅 PowerShell 引擎事件' }
        @{ Cmd = 'Register-ObjectEvent'; Desc = '订阅 .NET 对象的事件' }
        @{ Cmd = 'Remove-Event'; Desc = '从事件队列中删除事件' }
        @{ Cmd = 'Remove-PSBreakpoint'; Desc = '删除会话中的断点' }
        @{ Cmd = 'Remove-TypeData'; Desc = '删除扩展类型数据' }
        @{ Cmd = 'Remove-Variable'; Desc = '删除变量及其值' }
        @{ Cmd = 'Select-Object'; Desc = '选择对象的指定属性' }
        @{ Cmd = 'Select-String'; Desc = '在文本中查找匹配模式' }
        @{ Cmd = 'Select-Xml'; Desc = '用 XPath 查询 XML 内容' }
        @{ Cmd = 'Send-MailMessage'; Desc = '通过 SMTP 发送电子邮件' }
        @{ Cmd = 'Set-Alias'; Desc = '设置或更改命令别名' }
        @{ Cmd = 'Set-Date'; Desc = '更改系统日期和时间' }
        @{ Cmd = 'Set-PSBreakpoint'; Desc = '在脚本中设置断点' }
        @{ Cmd = 'Set-TraceSource'; Desc = '配置指定的跟踪源' }
        @{ Cmd = 'Set-Variable'; Desc = '设置变量的值' }
        @{ Cmd = 'Show-Command'; Desc = '以图形窗口显示命令详情' }
        @{ Cmd = 'Sort-Object'; Desc = '按属性值对对象排序' }
        @{ Cmd = 'Start-Sleep'; Desc = '挂起会话指定的时间' }
        @{ Cmd = 'Tee-Object'; Desc = '保存输出并传递到管道' }
        @{ Cmd = 'Trace-Command'; Desc = '跟踪命令或表达式的执行' }
        @{ Cmd = 'Unblock-File'; Desc = '解除文件的网络阻止标记' }
        @{ Cmd = 'Unregister-Event'; Desc = '取消事件订阅' }
        @{ Cmd = 'Update-FormatData'; Desc = '更新会话中的格式数据' }
        @{ Cmd = 'Update-List'; Desc = '添加或删除列表属性中的项' }
        @{ Cmd = 'Update-TypeData'; Desc = '更新会话的扩展类型数据' }
        @{ Cmd = 'Wait-Debugger'; Desc = '暂停脚本以等待调试器' }
        @{ Cmd = 'Wait-Event'; Desc = '等待事件被触发' }
        @{ Cmd = 'Write-Debug'; Desc = '向调试流写入消息' }
        @{ Cmd = 'Write-Error'; Desc = '向错误流写入错误信息' }
        @{ Cmd = 'Write-Host'; Desc = '直接向控制台写入输出' }
        @{ Cmd = 'Write-Information'; Desc = '向信息流写入消息' }
        @{ Cmd = 'Write-Output'; Desc = '将对象写入输出流' }
        @{ Cmd = 'Write-Progress'; Desc = '显示命令执行的进度' }
        @{ Cmd = 'Write-Verbose'; Desc = '向详细流写入消息' }
        @{ Cmd = 'Write-Warning'; Desc = '向警告流写入警告信息' }
    )
    'Microsoft.PowerShell.Management' = @(
        @{ Cmd = 'Add-Computer'; Desc = '将计算机加入域或工作组' }
        @{ Cmd = 'Add-Content'; Desc = '向文件追加内容' }
        @{ Cmd = 'Checkpoint-Computer'; Desc = '创建系统还原点' }
        @{ Cmd = 'Clear-Content'; Desc = '清空文件内容' }
        @{ Cmd = 'Clear-EventLog'; Desc = '清空事件日志' }
        @{ Cmd = 'Clear-Item'; Desc = '清除项的值' }
        @{ Cmd = 'Clear-ItemProperty'; Desc = '清除项的属性值' }
        @{ Cmd = 'Clear-RecycleBin'; Desc = '清空回收站' }
        @{ Cmd = 'Complete-Transaction'; Desc = '提交事务' }
        @{ Cmd = 'Convert-Path'; Desc = '转换路径为提供程序路径' }
        @{ Cmd = 'Copy-Item'; Desc = '复制项到指定位置' }
        @{ Cmd = 'Copy-ItemProperty'; Desc = '复制项的属性' }
        @{ Cmd = 'Debug-Process'; Desc = '调试本机进程' }
        @{ Cmd = 'Disable-ComputerRestore'; Desc = '禁用系统还原功能' }
        @{ Cmd = 'Enable-ComputerRestore'; Desc = '启用系统还原功能' }
        @{ Cmd = 'Get-ChildItem'; Desc = '获取目录中的子项' }
        @{ Cmd = 'Get-Clipboard'; Desc = '获取剪贴板内容' }
        @{ Cmd = 'Get-ComputerInfo'; Desc = '获取计算机系统信息' }
        @{ Cmd = 'Get-ComputerRestorePoint'; Desc = '获取系统还原点' }
        @{ Cmd = 'Get-Content'; Desc = '读取文件内容' }
        @{ Cmd = 'Get-ControlPanelItem'; Desc = '获取控制面板项' }
        @{ Cmd = 'Get-EventLog'; Desc = '获取事件日志' }
        @{ Cmd = 'Get-HotFix'; Desc = '获取已安装的修补程序' }
        @{ Cmd = 'Get-Item'; Desc = '获取指定路径下的项' }
        @{ Cmd = 'Get-ItemProperty'; Desc = '获取项的属性' }
        @{ Cmd = 'Get-ItemPropertyValue'; Desc = '获取项的属性值' }
        @{ Cmd = 'Get-Location'; Desc = '获取当前工作位置' }
        @{ Cmd = 'Get-Process'; Desc = '获取本机正在运行的进程' }
        @{ Cmd = 'Get-PSDrive'; Desc = '获取 PowerShell 驱动器' }
        @{ Cmd = 'Get-PSProvider'; Desc = '获取 PowerShell 提供程序' }
        @{ Cmd = 'Get-Service'; Desc = '获取本机或远程服务' }
        @{ Cmd = 'Get-TimeZone'; Desc = '获取系统时区' }
        @{ Cmd = 'Get-Transaction'; Desc = '获取当前事务' }
        @{ Cmd = 'Get-WmiObject'; Desc = '获取 WMI 对象' }
        @{ Cmd = 'Invoke-Item'; Desc = '对项执行默认操作' }
        @{ Cmd = 'Invoke-WmiMethod'; Desc = '调用 WMI 方法' }
        @{ Cmd = 'Join-Path'; Desc = '连接路径和子路径' }
        @{ Cmd = 'Limit-EventLog'; Desc = '设置事件日志限制' }
        @{ Cmd = 'Move-Item'; Desc = '移动项到新位置' }
        @{ Cmd = 'Move-ItemProperty'; Desc = '移动项的属性' }
        @{ Cmd = 'New-EventLog'; Desc = '新建事件日志' }
        @{ Cmd = 'New-Item'; Desc = '创建新项' }
        @{ Cmd = 'New-ItemProperty'; Desc = '新建项的属性' }
        @{ Cmd = 'New-PSDrive'; Desc = '新建 PowerShell 驱动器' }
        @{ Cmd = 'New-Service'; Desc = '新建 Windows 服务' }
        @{ Cmd = 'New-WebServiceProxy'; Desc = '新建 Web 服务代理' }
        @{ Cmd = 'Pop-Location'; Desc = '弹出位置堆栈' }
        @{ Cmd = 'Push-Location'; Desc = '压入位置堆栈' }
        @{ Cmd = 'Register-WmiEvent'; Desc = '订阅 WMI 事件' }
        @{ Cmd = 'Remove-Computer'; Desc = '将计算机移出域' }
        @{ Cmd = 'Remove-EventLog'; Desc = '删除事件日志' }
        @{ Cmd = 'Remove-Item'; Desc = '删除指定项' }
        @{ Cmd = 'Remove-ItemProperty'; Desc = '删除项的属性' }
        @{ Cmd = 'Remove-PSDrive'; Desc = '删除 PowerShell 驱动器' }
        @{ Cmd = 'Remove-WmiObject'; Desc = '删除 WMI 对象' }
        @{ Cmd = 'Rename-Computer'; Desc = '重命名计算机' }
        @{ Cmd = 'Rename-Item'; Desc = '重命名项' }
        @{ Cmd = 'Rename-ItemProperty'; Desc = '重命名项的属性' }
        @{ Cmd = 'Reset-ComputerMachinePassword'; Desc = '重置机器账户密码' }
        @{ Cmd = 'Resolve-Path'; Desc = '解析路径中的通配符' }
        @{ Cmd = 'Restart-Computer'; Desc = '重启计算机' }
        @{ Cmd = 'Restart-Service'; Desc = '重启一项服务' }
        @{ Cmd = 'Restore-Computer'; Desc = '还原计算机到还原点' }
        @{ Cmd = 'Resume-Service'; Desc = '恢复已暂停的服务' }
        @{ Cmd = 'Set-Clipboard'; Desc = '设置剪贴板内容' }
        @{ Cmd = 'Set-Content'; Desc = '写入文件内容' }
        @{ Cmd = 'Set-Item'; Desc = '设置项的值' }
        @{ Cmd = 'Set-ItemProperty'; Desc = '设置项的属性值' }
        @{ Cmd = 'Set-Location'; Desc = '切换当前工作目录' }
        @{ Cmd = 'Set-Service'; Desc = '修改服务配置' }
        @{ Cmd = 'Set-TimeZone'; Desc = '设置系统时区' }
        @{ Cmd = 'Set-WmiInstance'; Desc = '设置 WMI 实例' }
        @{ Cmd = 'Show-ControlPanelItem'; Desc = '打开控制面板项' }
        @{ Cmd = 'Show-EventLog'; Desc = '打开事件查看器' }
        @{ Cmd = 'Split-Path'; Desc = '拆分路径的各个部分' }
        @{ Cmd = 'Start-Process'; Desc = '启动一个或多个进程' }
        @{ Cmd = 'Start-Service'; Desc = '启动一项服务' }
        @{ Cmd = 'Start-Transaction'; Desc = '开始新事务' }
        @{ Cmd = 'Stop-Computer'; Desc = '关闭计算机' }
        @{ Cmd = 'Stop-Process'; Desc = '终止指定进程' }
        @{ Cmd = 'Stop-Service'; Desc = '停止一项服务' }
        @{ Cmd = 'Suspend-Service'; Desc = '暂停一项服务' }
        @{ Cmd = 'Test-ComputerSecureChannel'; Desc = '测试域安全通道' }
        @{ Cmd = 'Test-Connection'; Desc = '测试网络连接' }
        @{ Cmd = 'Test-Path'; Desc = '测试路径是否存在' }
        @{ Cmd = 'Undo-Transaction'; Desc = '回滚当前事务' }
        @{ Cmd = 'Use-Transaction'; Desc = '在事务中运行脚本' }
        @{ Cmd = 'Wait-Process'; Desc = '等待进程结束' }
        @{ Cmd = 'Write-EventLog'; Desc = '写入事件日志' }
    )
    'Microsoft.PowerShell.Core' = @(
        @{ Cmd = 'Add-History'; Desc = '向会话历史添加条目' }
        @{ Cmd = 'Add-PSSnapin'; Desc = '向会话添加管理单元' }
        @{ Cmd = 'Clear-History'; Desc = '清除会话的命令历史' }
        @{ Cmd = 'Connect-PSSession'; Desc = '重新连接已断开的会话' }
        @{ Cmd = 'Debug-Job'; Desc = '调试正在运行的后台作业' }
        @{ Cmd = 'Disable-PSRemoting'; Desc = '禁用计算机的远程管理功能' }
        @{ Cmd = 'Disable-PSSessionConfiguration'; Desc = '禁用本机的会话配置' }
        @{ Cmd = 'Disconnect-PSSession'; Desc = '断开当前连接的会话' }
        @{ Cmd = 'Enable-PSRemoting'; Desc = '启用计算机的远程管理功能' }
        @{ Cmd = 'Enable-PSSessionConfiguration'; Desc = '启用本机的会话配置' }
        @{ Cmd = 'Enter-PSHostProcess'; Desc = '进入本机进程的交互会话' }
        @{ Cmd = 'Enter-PSSession'; Desc = '进入远程会话进行交互' }
        @{ Cmd = 'Exit-PSHostProcess'; Desc = '退出进程的交互会话' }
        @{ Cmd = 'Exit-PSSession'; Desc = '退出远程交互会话' }
        @{ Cmd = 'Export-Console'; Desc = '导出会话的管理单元配置' }
        @{ Cmd = 'Export-ModuleMember'; Desc = '导出模块的成员' }
        @{ Cmd = 'ForEach-Object'; Desc = '对每个输入对象执行脚本块' }
        @{ Cmd = 'Get-Command'; Desc = '列出可用的命令' }
        @{ Cmd = 'Get-Help'; Desc = '查看命令的帮助文档' }
        @{ Cmd = 'Get-History'; Desc = '获取会话的命令历史' }
        @{ Cmd = 'Get-Job'; Desc = '获取后台作业的信息' }
        @{ Cmd = 'Get-Module'; Desc = '列出已导入的模块' }
        @{ Cmd = 'Get-PSHostProcessInfo'; Desc = '获取本机 PowerShell 进程信息' }
        @{ Cmd = 'Get-PSSession'; Desc = '获取当前的远程会话' }
        @{ Cmd = 'Get-PSSessionCapability'; Desc = '查看会话配置的能力' }
        @{ Cmd = 'Get-PSSessionConfiguration'; Desc = '获取本机的会话配置' }
        @{ Cmd = 'Get-PSSnapin'; Desc = '获取已加载的管理单元' }
        @{ Cmd = 'Import-Module'; Desc = '导入 PowerShell 模块' }
        @{ Cmd = 'Invoke-Command'; Desc = '在本地或远程运行命令' }
        @{ Cmd = 'Invoke-History'; Desc = '重新运行历史中的命令' }
        @{ Cmd = 'New-Module'; Desc = '从脚本块创建动态模块' }
        @{ Cmd = 'New-ModuleManifest'; Desc = '创建模块清单文件' }
        @{ Cmd = 'New-PSRoleCapabilityFile'; Desc = '创建角色能力文件' }
        @{ Cmd = 'New-PSSession'; Desc = '创建远程会话' }
        @{ Cmd = 'New-PSSessionConfigurationFile'; Desc = '创建会话配置文件' }
        @{ Cmd = 'New-PSSessionOption'; Desc = '创建会话的高级选项' }
        @{ Cmd = 'New-PSTransportOption'; Desc = '创建会话传输选项' }
        @{ Cmd = 'Out-Default'; Desc = '将输出发送到默认输出器' }
        @{ Cmd = 'Out-Host'; Desc = '把输出发送到控制台' }
        @{ Cmd = 'Out-Null'; Desc = '丢弃所有输出' }
        @{ Cmd = 'Receive-Job'; Desc = '获取后台作业的结果' }
        @{ Cmd = 'Receive-PSSession'; Desc = '获取断开会话的结果' }
        @{ Cmd = 'Register-ArgumentCompleter'; Desc = '注册参数补全器' }
        @{ Cmd = 'Register-PSSessionConfiguration'; Desc = '注册新的会话配置' }
        @{ Cmd = 'Remove-Job'; Desc = '删除后台作业' }
        @{ Cmd = 'Remove-Module'; Desc = '卸载已导入的模块' }
        @{ Cmd = 'Remove-PSSession'; Desc = '关闭远程会话' }
        @{ Cmd = 'Remove-PSSnapin'; Desc = '移除管理单元' }
        @{ Cmd = 'Resume-Job'; Desc = '继续挂起的作业' }
        @{ Cmd = 'Save-Help'; Desc = '下载并保存帮助文档' }
        @{ Cmd = 'Set-PSDebug'; Desc = '开关脚本调试功能' }
        @{ Cmd = 'Set-PSSessionConfiguration'; Desc = '修改会话配置的属性' }
        @{ Cmd = 'Set-StrictMode'; Desc = '设置严格的语法检查' }
        @{ Cmd = 'Start-Job'; Desc = '启动后台作业' }
        @{ Cmd = 'Stop-Job'; Desc = '停止后台作业' }
        @{ Cmd = 'Suspend-Job'; Desc = '挂起后台作业' }
        @{ Cmd = 'Test-ModuleManifest'; Desc = '验证模块清单文件' }
        @{ Cmd = 'Test-PSSessionConfigurationFile'; Desc = '验证会话配置文件' }
        @{ Cmd = 'Unregister-PSSessionConfiguration'; Desc = '注销会话配置' }
        @{ Cmd = 'Update-Help'; Desc = '更新帮助文档' }
        @{ Cmd = 'Wait-Job'; Desc = '等待作业完成' }
        @{ Cmd = 'Where-Object'; Desc = '按条件筛选对象' }
    )
    'DSU Theme' = @(
        @{ Cmd = '/day'; Desc = '切换到白天（暖白）主题' }
        @{ Cmd = '/night'; Desc = '切换到黑夜（深色）主题' }
        @{ Cmd = '/showcli'; Desc = '展示命令行索引树' }
    )
}
