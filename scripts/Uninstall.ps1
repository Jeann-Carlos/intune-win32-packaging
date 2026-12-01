<#
.SYNOPSIS
    Generic MSI uninstall by product code for an Intune Win32 app.
.PARAMETER ProductCode
    The MSI ProductCode GUID, including braces, e.g. {0000...-...}.
.PARAMETER LogDir
    Where to write the uninstall log. Defaults to the Windows temp folder.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidatePattern('^\{[0-9A-Fa-f-]{36}\}$')][string]$ProductCode,
    [string]$LogDir = $env:TEMP
)
$ErrorActionPreference = 'Stop'
$log  = Join-Path $LogDir "uninstall.$($ProductCode.Trim('{}')).log"
$args = @('/x', $ProductCode, '/qn', '/norestart', '/l*v', "`"$log`"")
$p = Start-Process msiexec.exe -ArgumentList $args -Wait -PassThru
Write-Host "msiexec exit code: $($p.ExitCode); log: $log"
exit $p.ExitCode
