# the WSL package doesn't turn on the Virtual Machine Platform feature, without
# which registering a distribution fails with 0x80370114. Enabling it needs an
# elevated wsl.exe and takes effect after a reboot
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
# no UAC prompt when this shell is already elevated; give up after 15 minutes instead of hanging
if (-not $isAdmin) { Write-Host "NOTE: not running as administrator. A UAC prompt will appear; rerun from an elevated PowerShell to skip it." }
$startArgs = @{ FilePath = "wsl.exe"; ArgumentList = "--install --no-distribution"; PassThru = $true }
if ($isAdmin) { $startArgs.NoNewWindow = $true } else { $startArgs.Verb = "RunAs" }
$proc = Start-Process @startArgs
$null = $proc.Handle
if (-not $proc.WaitForExit(900000)) {
    & taskkill.exe /F /T /PID $proc.Id 2>&1 | Out-Null
    Write-Host "wsl --install timed out"
    exit 1
}
$code = $proc.ExitCode
# 3010 means the feature was enabled and a reboot is pending
if ($code -ne 0 -and $code -ne 3010) {
    Write-Host "wsl --install --no-distribution failed with exit code $code"
    exit 1
}
Write-Host "reboot to finish enabling the Virtual Machine Platform"
