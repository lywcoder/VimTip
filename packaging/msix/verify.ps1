# Build a temporary package only. Never sign, trust, install or upload it.
$ErrorActionPreference = 'Stop'
$root = Split-Path (Split-Path $PSScriptRoot)
$work = Join-Path ([IO.Path]::GetTempPath()) ("VimTip-Pack-" + [guid]::NewGuid())
$payload = Join-Path $work 'payload'
$unpacked = Join-Path $work 'unpacked'
$tool = Get-ChildItem 'C:\Program Files (x86)\Windows Kits\10\bin\*\x64\makeappx.exe' | Sort-Object FullName -Descending | Select-Object -First 1
if (!$tool) { throw 'Windows SDK MakeAppx required' }
New-Item -ItemType Directory -Path "$payload\Assets" -Force | Out-Null
Copy-Item "$root\windows\build\VimTip.exe","$root\windows\AutoHotkey-LICENSE.txt","$root\THIRD_PARTY_NOTICES.md","$PSScriptRoot\AppxManifest.xml" $payload
Add-Type -AssemblyName System.Drawing
foreach ($n in 44,50,150) {
    $ico = [Drawing.Icon]::new("$root\windows\installer\VimTip.ico",256,256)
    $image = $ico.ToBitmap()
    $scaled = [Drawing.Bitmap]::new($image,$n,$n)
    try { $scaled.Save("$payload\Assets\Logo$n.png",[Drawing.Imaging.ImageFormat]::Png) }
    finally { $scaled.Dispose(); $image.Dispose(); $ico.Dispose() }
}
& $tool.FullName pack /d $payload /p "$work\VimTip.msix"
if ($LASTEXITCODE) { throw 'MSIX pack failed' }
& $tool.FullName unpack /p "$work\VimTip.msix" /d $unpacked
if ($LASTEXITCODE) { throw 'MSIX unpack failed' }
foreach ($file in 'VimTip.exe','AutoHotkey-LICENSE.txt','THIRD_PARTY_NOTICES.md','Assets\Logo44.png','Assets\Logo50.png','Assets\Logo150.png') {
    if ((Get-FileHash "$payload\$file").Hash -ne (Get-FileHash "$unpacked\$file").Hash) { throw "Payload mismatch $file" }
}
if (!(Test-Path "$unpacked\AppxManifest.xml")) { throw 'No package manifest' }
Write-Host 'PASS MSIX pack / unpack / binary comparison. No certificate or OS registration used.'
