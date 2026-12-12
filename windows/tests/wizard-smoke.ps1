# Only for the disposable Windows CI user. Exercise real setup, upgrade and uninstall dialogs.
$ErrorActionPreference = 'Stop'
if ($env:GITHUB_ACTIONS -ne 'true' -or $env:RUNNER_ENVIRONMENT -ne 'github-hosted') {
    throw 'Use a GitHub-hosted Windows runner'
}
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes
$reg = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\VimTip'
$homeDir = Join-Path $env:LOCALAPPDATA 'Programs\VimTip'
$settings = Join-Path $env:APPDATA 'VimTip\settings.ini'
$exe = Join-Path $homeDir 'VimTip.exe'
if ((Test-Path $reg) -or (Test-Path $homeDir) -or (Test-Path $settings)) { throw 'Expected a clean test user' }

function Find-ElementByName($Parent, $Name) {
    $condition = New-Object System.Windows.Automation.PropertyCondition(
        [System.Windows.Automation.AutomationElement]::NameProperty, $Name)
    $scope = [System.Windows.Automation.TreeScope]::Descendants
    if ($Parent -eq [System.Windows.Automation.AutomationElement]::RootElement) {
        $scope = [System.Windows.Automation.TreeScope]::Children
    }
    $timeout = [DateTime]::UtcNow.AddSeconds(15)
    do {
        $match = $Parent.FindFirst($scope, $condition)
        if ($match) { return $match }
        Start-Sleep -Milliseconds 250
    } while ([DateTime]::UtcNow -lt $timeout)
    throw "Control missing: $Name"
}
function Invoke-Wizard($Path, $Action, $ExpectedVersion) {
    $removing = $Action -eq '卸载'
    $title = if ($removing) { '卸载 VimTip' } else { '安装 VimTip' }
    $process = Start-Process -FilePath $Path -PassThru
    $window = Find-ElementByName ([System.Windows.Automation.AutomationElement]::RootElement) $title
    if (!$removing) {
        $box = Find-ElementByName $window '安装完成后打开 VimTip'
        $toggle = $box.GetCurrentPattern([System.Windows.Automation.TogglePattern]::Pattern)
        if ($toggle.Current.ToggleState -eq 'On') { $toggle.Toggle() }
    }
    $button = Find-ElementByName $window $Action
    $button.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke()
    if (!$process.WaitForExit(20000) -or $process.ExitCode -ne 0) { throw "Wizard failed: $Action" }
    if ($removing) {
        for ($i=0; $i -lt 60 -and (Test-Path $reg); $i++) { Start-Sleep -Milliseconds 200 }
        if ((Test-Path $reg) -or (Test-Path $exe) -or (Test-Path "$homeDir\Uninstall.exe")) { throw 'Uninstall incomplete' }
    } else {
        if ((Get-ItemProperty $reg).DisplayVersion -ne $ExpectedVersion -or (Get-Item $exe).VersionInfo.ProductVersion -ne $ExpectedVersion) {
            throw 'Installed version mismatch'
        }
    }
    Write-Host "PASS $Action $ExpectedVersion"
}
$setup = "$PWD\windows\build\VimTip-1.1.3-Setup-x64.exe"
Expand-Archive -LiteralPath VimTip-1.1.2-Windows-x64.zip -DestinationPath "$env:RUNNER_TEMP\previous"
Invoke-Wizard "$env:RUNNER_TEMP\previous\VimTip-1.1.2-Setup-x64.exe" '安装' '1.1.2'
New-Item -ItemType Directory -Force (Split-Path $settings) | Out-Null
Set-Content -LiteralPath $settings -Value @('[Options]','TapMs=237','HudMs=815') -Encoding Unicode
$expected = (Get-FileHash $settings).Hash
Invoke-Wizard $setup '更新' '1.1.3'
if ((Get-FileHash $settings).Hash -ne $expected) { throw 'Upgrade lost settings' }
if ((Get-FileHash $exe).Hash -ne (Get-FileHash windows\build\VimTip.exe).Hash) { throw 'Wrong payload' }
Invoke-Wizard "$homeDir\Uninstall.exe" '卸载' ''
if ((Get-FileHash $settings).Hash -ne $expected) { throw 'Uninstall lost settings' }
Invoke-Wizard $setup '安装' '1.1.3'
Invoke-Wizard "$homeDir\Uninstall.exe" '卸载' ''
Write-Host 'PASS settings retained across upgrade, removal and reinstall'
