[CmdletBinding(SupportsShouldProcess)]
param(
    [ValidateSet('Status', 'InstallAccio', 'OpenAccio', 'InstallDesktop', 'InstallCode')]
    [string]$Action = 'Status',
    [string]$InstallerPath = (Join-Path $PSScriptRoot 'AccioMagic-Windows-x64-Test-0.2.0.msi')
)

$ErrorActionPreference = 'Stop'
$packageVersion = [version]'0.2.0.0'
$packageHash = '638B2C70C7DCDA9A1D3B129B17C05C6430C0DCAADCF61636959558F95B1B08D6'

if ($env:OS -ne 'Windows_NT') { throw 'This package requires Windows x64.' }
$architecture = if ($env:PROCESSOR_ARCHITEW6432) { $env:PROCESSOR_ARCHITEW6432 } else { $env:PROCESSOR_ARCHITECTURE }
$windowsBuild = [Environment]::OSVersion.Version.Build
$framework = Get-ItemPropertyValue -LiteralPath 'HKLM:\SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full' -Name Release -ErrorAction SilentlyContinue
$appRoot = Join-Path $env:LOCALAPPDATA 'AccioMagic\FriendTest'
$accioPath = Join-Path $appRoot 'Apps\AccioMagic.exe'
$dataPath = Join-Path $appRoot 'Data'

function Get-AccioVersion {
    if (Test-Path -LiteralPath $accioPath -PathType Leaf) {
        [version](Get-Item -LiteralPath $accioPath).VersionInfo.FileVersion
    }
}

function Test-ClaudeDesktop {
    $packages = Get-Command Get-AppxPackage -ErrorAction SilentlyContinue
    if ($packages) {
        $desktop = Get-AppxPackage -Name Claude -ErrorAction SilentlyContinue |
            Where-Object PackageFamilyName -eq 'Claude_pzs8sxrjxfjjc' | Select-Object -First 1
        if ($desktop) { return $true }
    }
    return (Test-Path -LiteralPath (Join-Path $env:LOCALAPPDATA 'AnthropicClaude\claude.exe') -PathType Leaf)
}

function Find-ClaudeCode {
    $directories = @((Join-Path $env:USERPROFILE '.local\bin'), (Join-Path $env:APPDATA 'npm'))
    foreach ($scope in 'Machine', 'User', 'Process') {
        $directories += ([Environment]::GetEnvironmentVariable('Path', $scope) -split ';')
    }
    foreach ($directory in $directories) {
        if ([string]::IsNullOrWhiteSpace($directory)) { continue }
        $folder = [Environment]::ExpandEnvironmentVariables($directory.Trim().Trim('"'))
        if (![IO.Path]::IsPathRooted($folder)) { continue }
        foreach ($name in 'claude.exe', 'claude.cmd') {
            $candidate = Join-Path $folder $name
            if (Test-Path -LiteralPath $candidate -PathType Leaf) { return $candidate }
        }
    }
}

function Show-DeploymentStatus {
    [pscustomobject]@{
        WindowsBuild            = $windowsBuild
        Architecture            = $architecture
        DotNetFrameworkReady    = [bool]($framework -ge 461808)
        AccioInstalledVersion   = Get-AccioVersion
        ActivationFilePresent   = Test-Path -LiteralPath (Join-Path $dataPath 'license.txt') -PathType Leaf
        ProxySettingsPresent    = Test-Path -LiteralPath (Join-Path $dataPath 'proxy.dat') -PathType Leaf
        WinGetAvailable         = [bool](Get-Command winget.exe -CommandType Application -ErrorAction SilentlyContinue)
        ClaudeDesktopDetected   = Test-ClaudeDesktop
        ClaudeCodeDetected      = [bool](Find-ClaudeCode)
    }
}

if ($Action -eq 'Status') { Show-DeploymentStatus; return }
if ($architecture -ne 'AMD64' -or $windowsBuild -lt 18362 -or $framework -lt 461808) {
    throw 'Accio deployment requires Windows x64 (build 18362 or later) and .NET Framework 4.7.2 or later.'
}

switch ($Action) {
    'InstallAccio' {
        $installed = Get-AccioVersion
        if ($installed -and $installed -ge $packageVersion) { Show-DeploymentStatus; return }
        $package = (Resolve-Path -LiteralPath $InstallerPath).ProviderPath
        if ((Get-FileHash -LiteralPath $package -Algorithm SHA256).Hash -ne $packageHash) {
            throw 'The Accio MSI SHA-256 does not match. Download the MSI again from the same deployment page.'
        }
        if (!$PSCmdlet.ShouldProcess('Accio Magic 0.2.0 for the current Windows user', 'Install verified MSI')) { return }
        $log = Join-Path $env:TEMP ('AccioMagic-install-' + [guid]::NewGuid().ToString('N') + '.log')
        $arguments = '/i "{0}" /norestart /L*v "{1}"' -f $package, $log
        $installer = Start-Process -FilePath (Join-Path $env:WINDIR 'System32\msiexec.exe') -ArgumentList $arguments -PassThru -Wait
        if ($installer.ExitCode -in 1641, 3010) { Write-Warning 'Restart Windows, then run Status before proceeding.'; return }
        if ($installer.ExitCode -ne 0) { throw "Accio MSI failed with exit code $($installer.ExitCode). Local log: $log" }
        if (!(Get-AccioVersion) -or (Get-AccioVersion) -lt $packageVersion) {
            throw 'MSI returned success, but the expected Accio executable was not found for this user.'
        }
    }
    'OpenAccio' {
        if (!(Get-AccioVersion)) { throw 'Install Accio for this user before opening it.' }
        if (!$PSCmdlet.ShouldProcess('Accio Magic', 'Open')) { return }
        Start-Process -FilePath $accioPath
    }
    { $_ -in 'InstallDesktop', 'InstallCode' } {
        $isDesktop = $Action -eq 'InstallDesktop'
        if (($isDesktop -and (Test-ClaudeDesktop)) -or (!$isDesktop -and (Find-ClaudeCode))) {
            Show-DeploymentStatus
            return
        }
        $packageId = if ($isDesktop) { 'Anthropic.Claude' } else { 'Anthropic.ClaudeCode' }
        $winget = Get-Command winget.exe -CommandType Application -ErrorAction SilentlyContinue
        if (!$winget) { throw 'WinGet is unavailable. Use the official Anthropic installation page in the deployment guide.' }
        if (!$PSCmdlet.ShouldProcess($packageId, 'Install from the WinGet source')) { return }
        & $winget.Source install --id $packageId --exact --source winget
        if ($LASTEXITCODE -ne 0) { throw "WinGet returned exit code $LASTEXITCODE. Check its output before trying again." }
        $detected = if ($isDesktop) { Test-ClaudeDesktop } else { [bool](Find-ClaudeCode) }
        if (!$detected) { Write-Warning 'Installation completed, but detection has not caught up. Open a new session and run Status.' }
    }
}
Show-DeploymentStatus
