param([Parameter(Mandatory=$true)][string]$Runtime)
$ErrorActionPreference='Stop'
$project=Split-Path $PSScriptRoot
$stage=Join-Path $project 'build'
New-Item -ItemType Directory -Force $stage | Out-Null
$compiler=Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
$opts=@('/nologo','/optimize+','/platform:x64','/target:winexe','/codepage:65001',"/win32icon:$PSScriptRoot\VimTip.ico",'/r:Microsoft.CSharp.dll','/r:System.Windows.Forms.dll','/r:System.Drawing.dll','/r:System.IO.Compression.dll')
$src=@("$PSScriptRoot\Install.cs","$PSScriptRoot\Wizard.cs")
& python "$project\build.py" $Runtime --output "$stage\VimTip.exe"
if ($LASTEXITCODE) {throw 'Application build failed'}
& $compiler @opts /define:REMOVE "/out:$stage\Uninstall.exe" @src
if ($LASTEXITCODE) {throw 'Uninstaller build failed'}
function Pack([string]$inputFile,[string]$target) {
    $out=[IO.File]::Create($target)
    try {
        $zip=[IO.Compression.GZipStream]::new($out,[IO.Compression.CompressionMode]::Compress)
        try { $inputStream=[IO.File]::OpenRead($inputFile);try {$inputStream.CopyTo($zip)}finally{$inputStream.Dispose()} }finally{$zip.Dispose()}
    } finally {$out.Dispose()}
}
Pack "$stage\VimTip.exe" "$stage\app.gz"
Pack "$stage\Uninstall.exe" "$stage\remove.gz"
Pack "$project\AutoHotkey-LICENSE.txt" "$stage\license.gz"
& $compiler @opts "/resource:$stage\app.gz,app.gz" "/resource:$stage\remove.gz,remove.gz" "/resource:$stage\license.gz,license.gz" "/out:$stage\VimTip-1.1.2-Setup-x64.exe" @src
if ($LASTEXITCODE) {throw 'Setup build failed'}
