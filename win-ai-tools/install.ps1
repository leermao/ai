# 一键在 Windows 上安装并配置：Git for Windows / PowerShell 7 / Windows Terminal / Node.js / uv / GitHub CLI /
# magpie / Claude Code / Codex / agy (Antigravity CLI) / Cursor
# 安装来源都是各工具官方地址（2026-12 核对）。每个工具的程序目录都会加进用户 PATH。
# 用 winget 装的工具会弹出管理员确认；其余装到当前用户目录。
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'   # 关掉进度条，大文件下载会快很多
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12   # 老版 PowerShell 默认不开 TLS 1.2
$env:CODEX_NON_INTERACTIVE = '1'           # Codex 安装脚本不再停下来问 y/N

$arch      = if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { 'arm64' } else { 'x64' }
$tmp       = Join-Path $env:TEMP 'ai-tools-setup'
$magpieDir = Join-Path $env:LOCALAPPDATA 'Programs\magpie'
New-Item -ItemType Directory -Force $tmp | Out-Null

function Update-SessionPath {
    $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
}

# 目录存在、又不在系统或用户 PATH 里时，追加到用户 PATH
function Add-UserPath([string]$dir) {
    if (-not (Test-Path $dir)) { return }
    $user = [Environment]::GetEnvironmentVariable('Path', 'User')
    $all  = ([Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + $user) -split ';' | ForEach-Object { $_.TrimEnd('\') }
    if ($all -notcontains $dir.TrimEnd('\')) {
        [Environment]::SetEnvironmentVariable('Path', "$user;$dir".Trim(';'), 'User')
    }
}

# 官方安装脚本放到子进程里跑：脚本里如果有 exit，也不会把本脚本一起关掉
function Invoke-RemoteInstaller([string]$url) {
    powershell -NoProfile -ExecutionPolicy Bypass -Command "irm '$url' | iex"
    if ($LASTEXITCODE -ne 0) { throw "官方安装脚本退出码 $LASTEXITCODE" }
}

# winget install 遇到已装的包会升级到最新；没有新版时返回下面两个退出码，也算成功
$wingetOk = 0, -1978335189, -1978335135   # 0x8A15002B 没有可用升级；0x8A150061 已安装
function Invoke-Winget([string]$id) {
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
        throw '没有 winget：请先在 Microsoft Store 安装「应用安装程序」(App Installer)'
    }
    winget install -e --id $id --source winget --silent --accept-source-agreements --accept-package-agreements
    if ($wingetOk -notcontains $LASTEXITCODE) { throw "winget 退出码 $LASTEXITCODE" }
}

function Install-Magpie {
    # magpie 的 Windows 版是单文件程序，没有安装器：放到固定目录，再建快捷方式
    New-Item -ItemType Directory -Force $magpieDir | Out-Null
    $exe = Join-Path $magpieDir 'magpie.exe'
    $suffix = if ($arch -eq 'arm64') { 'arm64' } else { 'amd64' }
    Invoke-WebRequest "https://usemagpie.ai/download/windows-$suffix" -OutFile $exe -UseBasicParsing

    $shell = New-Object -ComObject WScript.Shell
    foreach ($lnkDir in [Environment]::GetFolderPath('Desktop'), [Environment]::GetFolderPath('Programs')) {
        $lnk = $shell.CreateShortcut((Join-Path $lnkDir 'magpie.lnk'))
        $lnk.TargetPath = $exe
        $lnk.Save()
    }
}

function Install-Cursor {
    $setup = Join-Path $tmp "CursorUserSetup-$arch.exe"
    Invoke-WebRequest "https://api2.cursor.sh/updates/download/golden/win32-$arch-user/cursor/latest" -OutFile $setup -UseBasicParsing
    # Cursor 安装器同 VS Code：静默安装，装完不自动打开
    $p = Start-Process $setup -ArgumentList '/VERYSILENT', '/NORESTART', '/MERGETASKS=!runcode' -Wait -PassThru
    if ($p.ExitCode -ne 0) { throw "Cursor 安装器退出码 $($p.ExitCode)" }
}

# Cmd：装好后应能找到的命令；Dirs：要放进 PATH 的目录
# Upgrade：已装时也重跑安装，升级到最新。Windows Terminal、magpie、agy、Cursor 自带自动更新，已装就跳过
$tools = [ordered]@{
    'Git'              = @{ Cmd = 'git';    Upgrade = $true; Install = { Invoke-Winget 'Git.Git' };                   Dirs = "$env:ProgramFiles\Git\cmd" }
    'PowerShell 7'     = @{ Cmd = 'pwsh';   Upgrade = $true; Install = { Invoke-Winget 'Microsoft.PowerShell' };      Dirs = "$env:ProgramFiles\PowerShell\7" }
    'Windows Terminal' = @{ Cmd = 'wt';                      Install = { Invoke-Winget 'Microsoft.WindowsTerminal' } }
    'Node.js'          = @{ Cmd = 'node';   Upgrade = $true; Install = { Invoke-Winget 'OpenJS.NodeJS.LTS' };         Dirs = "$env:ProgramFiles\nodejs", "$env:APPDATA\npm" }
    'uv'               = @{ Cmd = 'uv';     Upgrade = $true; Install = { Invoke-Winget 'astral-sh.uv' };              Dirs = "$env:LOCALAPPDATA\Microsoft\WinGet\Links", "$env:USERPROFILE\.local\bin" }
    'GitHub CLI'       = @{ Cmd = 'gh';     Upgrade = $true; Install = { Invoke-Winget 'GitHub.cli' };                Dirs = "$env:ProgramFiles\GitHub CLI" }
    'magpie'           = @{ Cmd = 'magpie';                  Install = { Install-Magpie };                            Dirs = $magpieDir }
    'Claude Code'      = @{ Cmd = 'claude'; Upgrade = $true; Install = { Invoke-RemoteInstaller 'https://claude.ai/install.ps1' };            Dirs = "$env:USERPROFILE\.local\bin" }
    'Codex'            = @{ Cmd = 'codex';  Upgrade = $true; Install = { Invoke-RemoteInstaller 'https://chatgpt.com/codex/install.ps1' };     Dirs = "$env:LOCALAPPDATA\Programs\OpenAI\Codex\bin" }
    'agy'              = @{ Cmd = 'agy';                     Install = { Invoke-RemoteInstaller 'https://antigravity.google/cli/install.ps1' }; Dirs = "$env:LOCALAPPDATA\agy\bin" }
    'Cursor'           = @{ Cmd = 'cursor';                  Install = { Install-Cursor };                            Dirs = "$env:LOCALAPPDATA\Programs\cursor\resources\app\bin" }
}

$result = [ordered]@{}

# 允许 PowerShell 运行本机脚本：npm、npx 等命令要靠它。只改当前用户，不需要管理员权限
$policyErr = ''
if ((Get-ExecutionPolicy -Scope CurrentUser) -in 'Undefined', 'Restricted', 'AllSigned') {
    # 本脚本以 Bypass 运行，设置时会报「被更具体的作用域覆盖」，但设置本身已生效；下面读回结果确认
    try { Set-ExecutionPolicy -Scope CurrentUser RemoteSigned -Force } catch { $policyErr = "$_" }
}
$policy = Get-ExecutionPolicy -Scope CurrentUser
$result['运行脚本权限'] = if ($policy -in 'RemoteSigned', 'Unrestricted', 'Bypass') { "成功（$policy）" } else { "失败：当前是 $policy $policyErr" }

foreach ($name in $tools.Keys) {
    $t = $tools[$name]
    Update-SessionPath
    $had = [bool](Get-Command $t.Cmd -ErrorAction SilentlyContinue)
    try {
        if ($had -and -not $t.Upgrade) {
            Write-Host "[跳过] $name 已安装，它会自己更新" -ForegroundColor DarkGray
            $status = '已安装（自带自动更新）'
        } elseif ($had) {
            Write-Host "[升级] $name ..." -ForegroundColor Cyan
            & $t.Install
            $status = '已是最新版'
        } else {
            Write-Host "[安装] $name ..." -ForegroundColor Cyan
            & $t.Install
            $status = '安装成功'
        }
        foreach ($d in $t.Dirs) { Add-UserPath $d }
        Update-SessionPath
        if (-not (Get-Command $t.Cmd -ErrorAction SilentlyContinue)) { throw "装完后找不到命令 $($t.Cmd)" }
        $result[$name] = $status
    } catch {
        Write-Host "[失败] ${name}: $_" -ForegroundColor Red
        $result[$name] = "失败：$_"
    }
}

Write-Host "`n========== 安装结果 ==========" -ForegroundColor Yellow
$result.GetEnumerator() | ForEach-Object {
    $color = if ($_.Value -like '失败*') { 'Red' } else { 'Green' }
    Write-Host ("{0,-18} {1}" -f $_.Key, $_.Value) -ForegroundColor $color
}
Write-Host "`n请关掉这个窗口，再打开一个新的终端，就能直接用 git / pwsh / wt / node / npm / uv / gh / magpie / claude / codex / agy / cursor 命令。"
if (@($result.Values) -like '失败*') { exit 1 }
