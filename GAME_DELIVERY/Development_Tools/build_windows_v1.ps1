[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$GodotPath,

    [string]$WorkspaceRoot = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
)

$ErrorActionPreference = "Stop"
$WorkspaceRoot = (Resolve-Path -LiteralPath $WorkspaceRoot).Path
$GodotPath = (Resolve-Path -LiteralPath $GodotPath).Path
$DeliveryRoot = Join-Path $WorkspaceRoot "GAME_DELIVERY"
$ProjectRoot = Join-Path $DeliveryRoot "Game_Project"
$ToolsRoot = Join-Path $DeliveryRoot "Development_Tools"
$ReportRoot = Join-Path $DeliveryRoot "Build_Reports"
$OutputRoot = Join-Path $WorkspaceRoot "artifacts/v1-windows"
$BuildRoot = Join-Path $OutputRoot "export"
$InstallerRoot = Join-Path $OutputRoot "installer"
$LogsRoot = Join-Path $OutputRoot "logs"
$ExecutablePath = Join-Path $BuildRoot "CodeRealm.exe"
$InstallerPath = Join-Path $InstallerRoot "CodeRealm-Setup.exe"
$SourceBundlePath = Join-Path $OutputRoot "CodeRealm-source-delivery.zip"
$PortableBundlePath = Join-Path $OutputRoot "CodeRealm-Windows-x64-portable.zip"

foreach ($directory in @($OutputRoot, $BuildRoot, $InstallerRoot, $LogsRoot, $ReportRoot)) {
    New-Item -ItemType Directory -Force -Path $directory | Out-Null
}

function Invoke-GodotStage {
    param(
        [Parameter(Mandatory = $true)][string]$Name,
        [Parameter(Mandatory = $true)][string[]]$Arguments,
        [Parameter(Mandatory = $true)][string]$LogPath
    )

    Write-Output "STAGE_START | $Name"
    $output = (& $GodotPath @Arguments 2>&1 | Out-String)
    $exitCode = $LASTEXITCODE
    Set-Content -Path $LogPath -Value $output -Encoding UTF8
    Write-Output "STAGE_END | $Name | exit=$exitCode | log=$LogPath"
    if ($exitCode -ne 0) {
        throw "Godot stage '$Name' failed with exit code $exitCode. Log: $LogPath"
    }
    return $output
}

function Invoke-GameSmokeTest {
    param(
        [Parameter(Mandatory = $true)][string]$GamePath,
        [Parameter(Mandatory = $true)][string]$LogPath,
        [Parameter(Mandatory = $true)][string]$Label
    )

    if (-not (Test-Path -LiteralPath $GamePath -PathType Leaf)) {
        throw "$Label executable is missing: $GamePath"
    }

    $startInfo = New-Object System.Diagnostics.ProcessStartInfo
    $startInfo.FileName = $GamePath
    $startInfo.WorkingDirectory = Split-Path -Parent $GamePath
    $startInfo.Arguments = '--headless --quit-after 120 --log-file "' + $LogPath + '"'
    $startInfo.UseShellExecute = $false
    $process = New-Object System.Diagnostics.Process
    $process.StartInfo = $startInfo

    Write-Output "SMOKE_START | $Label"
    [void]$process.Start()
    if (-not $process.WaitForExit(120000)) {
        try { $process.Kill() } catch {}
        $process.Dispose()
        throw "$Label did not exit within 120 seconds."
    }

    $exitCode = $process.ExitCode
    $process.Dispose()
    $logText = if (Test-Path -LiteralPath $LogPath) { Get-Content -LiteralPath $LogPath -Raw } else { "" }
    if ($exitCode -ne 0) {
        throw "$Label exited with code $exitCode. Log: $LogPath"
    }
    if ($logText -match '(?im)^(ERROR:|SCRIPT ERROR:)|Failed to load GDExtension|Could not load library') {
        throw "$Label produced a Godot runtime error. Log: $LogPath"
    }
    Write-Output "SMOKE_PASS | $Label | exit=$exitCode"
}

# 1. Godot import, LimboAI provisioning, and integration tests.
$ChecksScript = Join-Path $ToolsRoot "run_v1_windows_checks.ps1"
& $ChecksScript -GodotConsolePath $GodotPath

# 2. Validate delivery tools and prepare a reproducible source package.
$python = (Get-Command python -ErrorAction Stop).Source
& $python -m compileall -q $ToolsRoot
if ($LASTEXITCODE -ne 0) {
    throw "Python delivery-tool syntax validation failed."
}

$EditorDllRelative = "GAME_DELIVERY/Game_Project/addons/limboai/bin/liblimboai.windows.editor.x86_64.dll"
$ReleaseDllRelative = "GAME_DELIVERY/Game_Project/addons/limboai/bin/liblimboai.windows.template_release.x86_64.dll"
$EditorDll = Join-Path $WorkspaceRoot $EditorDllRelative
$ReleaseDll = Join-Path $WorkspaceRoot $ReleaseDllRelative
foreach ($dll in @($EditorDll, $ReleaseDll)) {
    if (-not (Test-Path -LiteralPath $dll -PathType Leaf) -or (Get-Item -LiteralPath $dll).Length -le 0) {
        throw "Required Windows LimboAI runtime library is missing or empty: $dll"
    }
}

& git -C $WorkspaceRoot add -- $EditorDllRelative $ReleaseDllRelative
if ($LASTEXITCODE -ne 0) {
    throw "Could not stage verified LimboAI DLLs for the delivery manifest."
}

& $python (Join-Path $ToolsRoot "build_manifest.py")
if ($LASTEXITCODE -ne 0) {
    throw "Delivery manifest generation failed."
}
$ManifestRelative = "GAME_DELIVERY/Build_Reports/delivery_manifest.csv"
& git -C $WorkspaceRoot add -- $ManifestRelative
if ($LASTEXITCODE -ne 0) {
    throw "Could not stage the generated delivery manifest."
}

& $python (Join-Path $ToolsRoot "verify_delivery.py")
if ($LASTEXITCODE -ne 0) {
    throw "Git-index delivery verification failed."
}

& $python (Join-Path $ToolsRoot "package_delivery.py") --output $SourceBundlePath
if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $SourceBundlePath -PathType Leaf)) {
    throw "Reproducible source delivery ZIP generation failed."
}

# 3. Export the actual Windows x86_64 game using the checked-in export preset.
$ExportLog = Join-Path $LogsRoot "godot_windows_export.log"
$ExportArgs = @(
    "--headless",
    "--path", $ProjectRoot,
    "--export-release", "Windows Desktop", $ExecutablePath,
    "--log-file", $ExportLog
)
[void](Invoke-GodotStage -Name "Windows x86_64 export" -Arguments $ExportArgs -LogPath $ExportLog)
if (-not (Test-Path -LiteralPath $ExecutablePath -PathType Leaf) -or (Get-Item -LiteralPath $ExecutablePath).Length -lt 1MB) {
    throw "Windows export did not produce a valid CodeRealm.exe."
}

$RuntimeDll = Get-ChildItem -LiteralPath $BuildRoot -Filter "liblimboai.windows.template_release.x86_64.dll" -File -Recurse | Select-Object -First 1
if ($null -eq $RuntimeDll -or $RuntimeDll.Length -le 0) {
    throw "The Windows export is missing the LimboAI template_release DLL."
}

# 4. Launch the exported build headlessly on the Windows runner.
$ExportSmokeLog = Join-Path $LogsRoot "exported_game_smoke.log"
Invoke-GameSmokeTest -GamePath $ExecutablePath -LogPath $ExportSmokeLog -Label "exported CodeRealm.exe"

# 5. Build a real NSIS installer and test installation, launch, and uninstallation.
$makensisCommand = Get-Command makensis.exe -ErrorAction SilentlyContinue
if ($null -eq $makensisCommand) {
    $choco = Get-Command choco.exe -ErrorAction Stop
    & $choco.Source install nsis --yes --no-progress
    if ($LASTEXITCODE -ne 0) {
        throw "Installing NSIS on the GitHub Windows runner failed."
    }
    $makensisCommand = Get-Command makensis.exe -ErrorAction SilentlyContinue
}

$MakeNsisPath = if ($null -ne $makensisCommand) { $makensisCommand.Source } else { "C:\Program Files (x86)\NSIS\makensis.exe" }
if (-not (Test-Path -LiteralPath $MakeNsisPath -PathType Leaf)) {
    throw "NSIS makensis.exe was not found after installation."
}

$NsisScript = Join-Path $DeliveryRoot "Packaging/CodeRealm.nsi"
& $MakeNsisPath "/DBUILD_DIR=$BuildRoot" "/DOUTPUT_DIR=$InstallerRoot" $NsisScript
if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $InstallerPath -PathType Leaf)) {
    throw "Code Realm NSIS installer compilation failed."
}

$InstallSmokeRoot = Join-Path $OutputRoot "install-smoke"
if (Test-Path -LiteralPath $InstallSmokeRoot) {
    Remove-Item -LiteralPath $InstallSmokeRoot -Recurse -Force
}
& $InstallerPath /S "/D=$InstallSmokeRoot"
if ($LASTEXITCODE -ne 0) {
    throw "Silent NSIS installation failed."
}

$InstalledExe = Join-Path $InstallSmokeRoot "CodeRealm.exe"
$InstalledRuntimeDll = Join-Path $InstallSmokeRoot "liblimboai.windows.template_release.x86_64.dll"
$InstallDeadline = (Get-Date).AddSeconds(60)
while ((-not (Test-Path -LiteralPath $InstalledExe -PathType Leaf) -or -not (Test-Path -LiteralPath $InstalledRuntimeDll -PathType Leaf)) -and (Get-Date) -lt $InstallDeadline) {
    Start-Sleep -Milliseconds 500
}
if (-not (Test-Path -LiteralPath $InstallSmokeRoot -PathType Container)) {
    throw "The installer did not create the requested installation directory: $InstallSmokeRoot"
}
if (-not (Test-Path -LiteralPath $InstalledExe -PathType Leaf) -or -not (Test-Path -LiteralPath $InstalledRuntimeDll -PathType Leaf)) {
    throw "The installed application is missing CodeRealm.exe or its LimboAI runtime library."
}
$InstallerSmokeLog = Join-Path $LogsRoot "installed_game_smoke.log"
Invoke-GameSmokeTest -GamePath $InstalledExe -LogPath $InstallerSmokeLog -Label "installed CodeRealm.exe"

$Uninstaller = Join-Path $InstallSmokeRoot "Uninstall.exe"
if (-not (Test-Path -LiteralPath $Uninstaller -PathType Leaf)) {
    throw "The NSIS installer did not create Uninstall.exe."
}
& $Uninstaller /S
if ($LASTEXITCODE -ne 0) {
    throw "Silent NSIS uninstallation failed."
}
$UninstallDeadline = (Get-Date).AddSeconds(60)
while (((Test-Path -LiteralPath $InstalledExe -PathType Leaf) -or (Test-Path -LiteralPath $InstalledRuntimeDll -PathType Leaf)) -and (Get-Date) -lt $UninstallDeadline) {
    Start-Sleep -Milliseconds 500
}
if ((Test-Path -LiteralPath $InstalledExe -PathType Leaf) -or (Test-Path -LiteralPath $InstalledRuntimeDll -PathType Leaf)) {
    throw "Uninstaller did not remove CodeRealm.exe and its LimboAI runtime library within 60 seconds."
}
if (Test-Path -LiteralPath $InstallSmokeRoot) {
    Remove-Item -LiteralPath $InstallSmokeRoot -Recurse -Force
}

# 6. Create portable package, build report, and SHA-256 checksums.
if (Test-Path -LiteralPath $PortableBundlePath) {
    Remove-Item -LiteralPath $PortableBundlePath -Force
}
Compress-Archive -Path (Join-Path $BuildRoot "*") -DestinationPath $PortableBundlePath -CompressionLevel Optimal

$HashFiles = @($ExecutablePath, $InstallerPath, $PortableBundlePath, $SourceBundlePath)
$HashLines = foreach ($file in $HashFiles) {
    $hash = (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash.ToLowerInvariant()
    "$hash  $([System.IO.Path]::GetFileName($file))"
}
$ChecksumPath = Join-Path $OutputRoot "SHA256SUMS.txt"
Set-Content -Path $ChecksumPath -Value $HashLines -Encoding ASCII

$BuildReport = @"
# Code Realm Windows V1 build report

- Result: **PASS — Release Candidate artifacts produced**
- Godot: 4.8.x (official Windows x86_64 build; SHA-256 verified before use)
- LimboAI: v1.9.0 (official Godot 4.8 archive SHA-256 verified)
- Target: Windows x86_64
- Godot import and integration tests: PASS (see V1_WINDOWS_TEST_REPORT.md)
- Delivery manifest and Git-index verification: PASS
- Source delivery ZIP: PASS
- Windows EXE export: PASS
- Exported EXE headless startup: PASS
- NSIS Setup.exe build: PASS
- Silent install and installed EXE startup: PASS
- Silent uninstall: PASS

Artifacts:
- CodeRealm.exe
- CodeRealm-Setup.exe
- CodeRealm-Windows-x64-portable.zip
- CodeRealm-source-delivery.zip
- SHA256SUMS.txt

The pipeline creates release-candidate artifacts only. It does not create a final v1.0.0 tag or publish a public release. Manual visual gameplay, accessibility, minimum-hardware performance, and clean physical-machine acceptance must be signed off separately.
"@
Set-Content -Path (Join-Path $OutputRoot "V1_WINDOWS_BUILD_REPORT.md") -Value $BuildReport -Encoding UTF8

Write-Output "V1_PIPELINE_RESULT | PASS | exe=$ExecutablePath | installer=$InstallerPath | bundle=$PortableBundlePath"
