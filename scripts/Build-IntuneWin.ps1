<#
.SYNOPSIS
    Wrap a source folder into a .intunewin package for Microsoft Intune.
.DESCRIPTION
    Thin wrapper around Microsoft's IntuneWinAppUtil.exe. The tool is not
    bundled here; download it from the Microsoft Win32 Content Prep Tool
    repository and pass its path with -Tool (or put it on PATH).
.PARAMETER Source
    Folder containing the installer and its payload.
.PARAMETER Setup
    The setup file inside -Source (for example Install.ps1, Setup.msi).
.PARAMETER Output
    Folder to write the .intunewin into.
.PARAMETER Tool
    Path to IntuneWinAppUtil.exe. Defaults to the name on PATH.
.EXAMPLE
    .\Build-IntuneWin.ps1 -Source ..\sample-app -Setup Install.ps1 -Output ..\out
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Source,
    [Parameter(Mandatory)][string]$Setup,
    [Parameter(Mandatory)][string]$Output,
    [string]$Tool = 'IntuneWinAppUtil.exe'
)
$ErrorActionPreference = 'Stop'

if (-not (Test-Path $Source))        { throw "Source folder not found: $Source" }
if (-not (Test-Path (Join-Path $Source $Setup))) { throw "Setup file not found in source: $Setup" }
New-Item -ItemType Directory -Force -Path $Output | Out-Null

# -q runs quietly; -c source, -s setup, -o output.
& $Tool -c $Source -s $Setup -o $Output -q
if ($LASTEXITCODE -ne 0) { throw "IntuneWinAppUtil exited with $LASTEXITCODE" }

$pkg = Get-ChildItem -Path $Output -Filter *.intunewin | Sort-Object LastWriteTime | Select-Object -Last 1
Write-Host "Packaged: $($pkg.FullName)"
