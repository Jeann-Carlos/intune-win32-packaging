# Detection for the sample app: present if the marker file exists.
if (Test-Path (Join-Path $env:ProgramData 'HelloTool\marker.txt')) {
    Write-Output 'Hello Tool present'
    exit 0
}
exit 0
