$ErrorActionPreference = 'Stop'
Remove-Item (Join-Path $env:ProgramData 'HelloTool') -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item 'HKLM:\SOFTWARE\HelloTool' -Recurse -Force -ErrorAction SilentlyContinue
Write-Host 'Hello Tool removed.'
exit 0
