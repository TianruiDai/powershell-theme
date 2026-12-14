# PROTOTYPE - usage examples for subtree-less commands (scp demo).
# THROWAWAY: answers "what should the usage-example block on a leaf
# command's detail page look like". Run: . .\prototype\scp-usage.ps1  then  /showscp
# Data model draft: a leaf entry may carry Usage / Example (strings or arrays;
# arrays render as paired lines, one mode per pair).

$script:ScpEntry = @{
    Cmd = 'scp'
    Desc = '在本地与服务器之间传文件'
    Group = 'DEV TOOLS'
    Usage = @(
        'scp <file> user@host:<path>'
        'scp user@host:<path> <local>'
        'scp -r <dir> user@host:<path>'
    )
    Example = @(
        'scp report.pdf matri@192.168.1.5:~/docs'
        'scp matri@192.168.1.5:~/data.csv .'
        'scp -r project/ matri@192.168.1.5:~/backup'
    )
}

$script:R = [string][char]27 + '[0m'
$script:O = [string][char]27 + '[38;2;255;117;0m'
$script:M = [string][char]27 + '[38;2;133;132;127m'

function Format-LeafUsageDetail {
    param($Entry)
    $head = '╔═ ' + $Entry.Cmd + ' ' + ('═' * 12)
    $lines = @('')
    $lines += ($script:O + $head + $script:R)
    $lines += ('║ ' + $Entry.Cmd + ': [' + $Entry.Desc + ']')
    $lines += ('║ Category: ' + $Entry.Group)
    $usages = @($Entry.Usage)
    $examples = @($Entry.Example)
    for ($i = 0; $i -lt $usages.Count; $i++) {
        $lines += ('║ Usage: ' + $usages[$i])
        if ($i -lt $examples.Count -and $examples[$i]) {
            $lines += ('║   Example: ' + $examples[$i])
        }
    }
    $lines += ('╚' + ('═' * 36))
    return $lines
}

function /showscp {
    Format-LeafUsageDetail -Entry $script:ScpEntry | ForEach-Object { Write-Host $_ }
}
