# Smart App Control blocks unsigned tools such as chezmoi.exe once it leaves
# evaluation mode, and it can't allow individual files, so turn it off before
# that happens (0 = off, 1 = on, 2 = evaluation). It can't be turned back on
# without reinstalling Windows
$key = "HKLM:\SYSTEM\CurrentControlSet\Control\CI\Policy"
if ((Get-ItemProperty $key -ErrorAction SilentlyContinue).VerifiedAndReputablePolicyState -eq 0) {
    exit 0
}
# CiTool reloads the policy so the change takes effect without a reboot
$command = "Set-ItemProperty '$key' -Name VerifiedAndReputablePolicyState -Type DWord -Value 0; CiTool.exe --refresh --json | Out-Null"
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
# no UAC prompt when this shell is already elevated
if (-not $isAdmin) { Write-Host "NOTE: not running as administrator. A UAC prompt will appear; rerun from an elevated PowerShell to skip it." }
$startArgs = @{ FilePath = "powershell.exe"; ArgumentList = @("-NoProfile", "-Command", "`"$command`""); PassThru = $true }
if ($isAdmin) { $startArgs.NoNewWindow = $true } else { $startArgs.Verb = "RunAs" }
$proc = Start-Process @startArgs
$null = $proc.Handle
if (-not $proc.WaitForExit(300000)) {
    & taskkill.exe /F /T /PID $proc.Id 2>&1 | Out-Null
    Write-Host "turning off Smart App Control timed out"
    exit 1
}
$code = $proc.ExitCode
if ($code -ne 0) {
    Write-Host "turning off Smart App Control failed with exit code $code"
    exit 1
}
