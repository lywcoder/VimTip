$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$build = Join-Path $root 'build'
$setup = Join-Path $build 'VimTip-1.1.3-Setup-x64.exe'
$test = Join-Path $env:TEMP ("VimTip-" + [guid]::NewGuid())
$compiler = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
& $compiler /nologo /platform:x64 /codepage:65001 /r:System.Windows.Forms.dll /r:System.Drawing.dll "/r:$setup" "/out:$build\InstallChecks.exe" "$PSScriptRoot\InstallChecks.cs"
if ($LASTEXITCODE) { throw 'Could not build installer tests' }
& "$build\InstallChecks.exe" $setup "$test\install"
if ($LASTEXITCODE) { throw 'Installer checks failed' }
$uiTest = Join-Path $test 'ui'
$installed = Start-Process -FilePath "$build\VimTip.exe" -ArgumentList "--self-test ""$uiTest""" -PassThru
if (!$installed.WaitForExit(60000)) {
    Stop-Process -Id $installed.Id
    throw 'Application self-test timed out'
}
Get-Content "$uiTest\result.txt" -Encoding UTF8
if ($installed.ExitCode) { throw 'Application self-test failed' }
