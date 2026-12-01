<#
.SYNOPSIS
    Detection-rule script for an Intune Win32 app.
.DESCRIPTION
    Intune reads STDOUT + exit code: print something and exit 0 when the app
    is present, print nothing and exit 0 (or non-zero) when it is not. This
    template checks the Windows uninstall registry for a DisplayName and a
    minimum DisplayVersion. Adjust the pattern and version for your app.
.PARAMETER NamePattern
    Wildcard matched against DisplayName in the uninstall keys.
.PARAMETER MinVersion
    Optional minimum version; detection fails if the installed version is lower.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$NamePattern,
    [version]$MinVersion
)
$roots = @(
    'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
    'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'
)
$hit = Get-ItemProperty $roots -ErrorAction SilentlyContinue |
    Where-Object { $_.DisplayName -like $NamePattern } |
    Select-Object -First 1

if (-not $hit) { exit 0 }                       # not found -> no STDOUT
if ($MinVersion) {
    $v = $null
    if ([version]::TryParse(($hit.DisplayVersion -as [string]), [ref]$v) -and $v -lt $MinVersion) {
        exit 0                                  # too old -> treat as not installed
    }
}
Write-Output "Installed: $($hit.DisplayName) $($hit.DisplayVersion)"
exit 0
