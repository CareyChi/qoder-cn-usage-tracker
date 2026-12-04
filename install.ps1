param(
    [switch]$NoTimer,
    [switch]$Uninstall
)

$ErrorActionPreference = 'Stop'
$repo = $PSScriptRoot
$bin = Join-Path $repo 'bin'
$venv = Join-Path $repo '.venv'
$python = Join-Path $venv 'Scripts\python.exe'
$taskName = 'qcut-sync'
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
$entries = @($userPath -split ';' | Where-Object { $_ -and $_.TrimEnd('\') -ne $bin.TrimEnd('\') })

if ($Uninstall) {
    if (Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue) {
        Unregister-ScheduledTask -TaskName $taskName -Confirm:$false
    }
    [Environment]::SetEnvironmentVariable('Path', ($entries -join ';'), 'User')
    $env:Path = (@($env:Path -split ';' | Where-Object { $_ -and $_.TrimEnd('\') -ne $bin.TrimEnd('\') }) -join ';')
    Write-Host 'Uninstalled launcher and scheduled sync. Your index and source files are retained.'
    exit 0
}

if (-not (Test-Path -LiteralPath $python -PathType Leaf)) {
    if (Get-Command py.exe -ErrorAction SilentlyContinue) {
        & py -3 -m venv $venv
    } else {
        & python -m venv $venv
    }
    if ($LASTEXITCODE -ne 0) { throw 'Could not create the virtual environment. Install Python 3.11 or newer.' }
}

& $python -c 'import sys; sys.exit(0 if sys.version_info >= (3, 11) else 1)'
if ($LASTEXITCODE -ne 0) { throw 'Python 3.11 or newer is required.' }
& $python -m pip install -r (Join-Path $repo 'requirements.txt')
if ($LASTEXITCODE -ne 0) { throw 'Dependency installation failed.' }

[Environment]::SetEnvironmentVariable('Path', (($entries + $bin) -join ';'), 'User')
if (($env:Path -split ';') -notcontains $bin) { $env:Path += ";$bin" }

if (-not $NoTimer) {
    $script = Join-Path $repo 'scripts\qcut-sync.py'
    $pythonw = Join-Path $venv 'Scripts\pythonw.exe'
    $action = New-ScheduledTaskAction -Execute $pythonw -Argument ('-X utf8 "{0}" --quiet' -f $script) -WorkingDirectory $repo
    $trigger = New-ScheduledTaskTrigger -Daily -At '03:00'
    $principal = New-ScheduledTaskPrincipal -UserId ([System.Security.Principal.WindowsIdentity]::GetCurrent().Name) -LogonType Interactive -RunLevel Limited
    $settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -MultipleInstances IgnoreNew -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries
    try {
        Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Principal $principal -Settings $settings -Force | Out-Null
        Write-Host 'Daily sync scheduled at 03:00 for the current user.'
    } catch {
        Write-Warning "Scheduled sync was not installed: $_"
        Write-Warning 'Run qcut sync manually, or rerun this installer when Task Scheduler is available.'
    }
}

Write-Host 'Installed. Open a new terminal, run qcut sync, then qcut.'
