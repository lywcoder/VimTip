# Package only tracked source and explicitly selected outputs.
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$dest = Join-Path $root 'dist-windows\1.2.0'
$stage = Join-Path $env:RUNNER_TEMP ('VimTip-release-' + [guid]::NewGuid())
New-Item -ItemType Directory -Force $dest, $stage | Out-Null
$setup = 'VimTip-1.2.0-Setup-x64.exe'
$source = 'VimTip-1.2.0-Source.zip'
$bundle = 'VimTip-1.2.0-Windows-x64.zip'
Copy-Item "$PSScriptRoot\build\$setup" "$dest\$setup"
$sources = Join-Path $env:RUNNER_TEMP ('VimTip-sources-' + [guid]::NewGuid())
$files = git -C $root ls-files -- THIRD_PARTY_NOTICES.md PRIVACY.md windows docs/windows.md docs/images/windows
if ($LASTEXITCODE) { throw 'Source listing failed' }
foreach ($path in $files) {
    $target = Join-Path $sources $path
    New-Item -ItemType Directory -Force (Split-Path $target) | Out-Null
    Copy-Item -LiteralPath (Join-Path $root $path) -Destination $target
}
Compress-Archive -Path "$sources\*" -DestinationPath "$dest\$source" -Force
Copy-Item "$dest\$setup", "$dest\$source" $stage
Copy-Item "$root\docs\windows.md" "$stage\README.md"
Copy-Item "$root\docs\images" "$stage\images" -Recurse
Copy-Item "$PSScriptRoot\AutoHotkey-LICENSE.txt", "$root\THIRD_PARTY_NOTICES.md", "$root\PRIVACY.md" $stage
$hashes = foreach ($name in @($setup,$source)) {
    $hash = (Get-FileHash "$dest\$name" -Algorithm SHA256).Hash.ToLowerInvariant()
    "$hash  $name"
}
$hashes | Set-Content "$stage\SHA256SUMS.txt" -Encoding Ascii
Compress-Archive -Path "$stage\*" -DestinationPath "$dest\$bundle" -Force
$hashes += (Get-FileHash "$dest\$bundle").Hash.ToLowerInvariant() + "  $bundle"
$hashes | Set-Content "$dest\SHA256SUMS.txt" -Encoding Ascii
$check = Join-Path $stage 'check'
Expand-Archive -LiteralPath "$dest\$bundle" -DestinationPath $check
foreach ($name in @($setup,$source)) {
    if ((Get-FileHash "$check\$name").Hash -ne (Get-FileHash "$dest\$name").Hash) { throw "Invalid archive entry: $name" }
}
Expand-Archive -LiteralPath "$check\$source" -DestinationPath "$check\source"
foreach ($name in @('src\Panel.ahk','src\Core.ahk','src\Widgets.ahk','installer\Wizard.cs','installer\VimTip.ico','runtime-source.zip','build-runtime.ps1','tests\verify.ps1')) {
    if ((Get-FileHash "$check\source\windows\$name").Hash -ne (Get-FileHash "$PSScriptRoot\$name").Hash) {
        throw "Source check failed: $name"
    }
}
foreach ($page in @('keyboard','hud','general')) {
    if (!(Test-Path "$check\images\windows\$page.png")) { throw 'Missing offline screenshot' }
}
Get-Content "$dest\SHA256SUMS.txt"
