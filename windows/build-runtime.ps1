$ErrorActionPreference = 'Stop'
$runtime = Join-Path $PSScriptRoot 'runtime'
if (!(Test-Path "$runtime\AutoHotkeyx.vcxproj")) {
    Expand-Archive -LiteralPath "$PSScriptRoot\runtime-source.zip" -DestinationPath $runtime
}
# Stamp only the extracted resource. Keep the upstream source archive intact.
$rc = Join-Path $runtime 'source\resources\AutoHotkey.rc'
$original = [IO.File]::ReadAllText($rc)
$updated = $original.Replace('1,1,3,0','1,2,0,0').Replace('"1.1.3"','"1.2.0"')
if ($updated -ne $original) { [IO.File]::WriteAllText($rc, $updated, [Text.UTF8Encoding]::new($false)) }
$props = Join-Path $runtime 'test-runtime.props'
$solutionDir = $runtime + '\'
MSBuild.exe "$runtime\AutoHotkeyx.vcxproj" /m:1 /v:minimal /p:Configuration=Release /p:Platform=x64 /p:PlatformToolset=v143 /p:WindowsTargetPlatformVersion=10.0.26100.0 /p:TrackFileAccess=false "/p:SolutionDir=$solutionDir" "/p:ForceImportBeforeCppTargets=$props"
if ($LASTEXITCODE) { throw 'AutoHotkey build failed' }
if ((Get-Item "$runtime\bin\AutoHotkey64.exe").VersionInfo.ProductVersion -ne '1.2.0') {
    throw 'Unexpected VimTip runtime version. Check runtime\source\resources\AutoHotkey.rc.'
}
