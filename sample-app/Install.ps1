# Sample "install": drop a marker file and a registry uninstall entry so the
# whole Intune loop (install -> detect -> uninstall) can be rehearsed without
# shipping any real installer. Replace this with your MSI/EXE in a real package.
$ErrorActionPreference = 'Stop'
$dir = Join-Path $env:ProgramData 'HelloTool'
New-Item -ItemType Directory -Force -Path $dir | Out-Null
'installed' | Set-Content (Join-Path $dir 'marker.txt')

$key = 'HKLM:\SOFTWARE\HelloTool'
New-Item -Path $key -Force | Out-Null
New-ItemProperty -Path $key -Name DisplayName    -Value 'Hello Tool'  -Force | Out-Null
New-ItemProperty -Path $key -Name DisplayVersion -Value '1.0.0'       -Force | Out-Null
Write-Host 'Hello Tool installed.'
exit 0
