<#
.SYNOPSIS
    Generic MSI install command for an Intune Win32 app.
.DESCRIPTION
    Runs msiexec silently, writes a per-package log, and returns msiexec's
    exit code unchanged so Intune can read 0 / 1641 / 3010 correctly.
    Point -MsiPath at the MSI shipped inside the package. Pass extra public
    properties (never secrets) via -Properties.
.PARAMETER MsiPath
    MSI file name relative to this script, or an absolute path.
.PARAMETER Properties
    Optional public MSI properties, e.g. 'ALLUSERS=1 REBOOT=ReallySuppress'.
.PARAMETER LogDir
    Where to write the install log. Defaults to the Windows temp folder.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$MsiPath,
    [string]$Properties = 'REBOOT=ReallySuppress',
    [string]$LogDir = $env:TEMP
)
$ErrorActionPreference = 'Stop'
if (-not [System.IO.Path]::IsPathRooted($MsiPath)) {
    $MsiPath = Join-Path $PSScriptRoot $MsiPath
}
if (-not (Test-Path $MsiPath)) { throw "MSI not found: $MsiPath" }

$log  = Join-Path $LogDir ("{0}.install.log" -f [IO.Path]::GetFileNameWithoutExtension($MsiPath))
$args = @('/i', "`"$MsiPath`"", '/qn', '/norestart', '/l*v', "`"$log`"") + $Properties.Split(' ')

$p = Start-Process msiexec.exe -ArgumentList $args -Wait -PassThru
Write-Host "msiexec exit code: $($p.ExitCode); log: $log"
exit $p.ExitCode   # 0 = ok, 1641/3010 = success + reboot
