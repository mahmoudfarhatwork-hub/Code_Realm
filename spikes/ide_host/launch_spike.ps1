[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string]$GodotPath = ""
)

$ErrorActionPreference = "Stop"

$GodotVersionPattern = '^4\.8\.stable(?:\.|$)'
$WryVersion = "v1.0.2"
$WryUrl = "https://github.com/doceazedo/godot_wry/releases/download/$WryVersion/godot_wry.zip"
$ExpectedSha256 = "706b407aca47df0626df26997a3e825a49c91985a199cead3d0b75d35fca783c"

function Resolve-GodotExecutable {
    param([string]$RequestedPath)

    if (-not [string]::IsNullOrWhiteSpace($RequestedPath)) {
        if (-not (Test-Path -LiteralPath $RequestedPath -PathType Leaf)) {
            throw "Godot executable was not found: $RequestedPath"
        }
        return (Resolve-Path -LiteralPath $RequestedPath).Path
    }

    $command = Get-Command "godot.exe" -ErrorAction SilentlyContinue
    if (-not $command) {
        $command = Get-Command "godot" -ErrorAction SilentlyContinue
    }
    if (-not $command) {
        throw "Godot 4.8 was not found. Pass -GodotPath with the full executable path."
    }

    return $command.Source
}

$GodotExecutable = Resolve-GodotExecutable -RequestedPath $GodotPath
$GodotVersionOutput = (& $GodotExecutable --version 2>&1 | Out-String).Trim()
if ($LASTEXITCODE -ne 0) {
    throw "Could not query the Godot version. Output: $GodotVersionOutput"
}
if ($GodotVersionOutput -notmatch $GodotVersionPattern) {
    throw "This spike requires Godot 4.8 stable. Found: $GodotVersionOutput"
}

$TemporaryRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("CodeRealm-IDE-Host-Spike-" + [Guid]::NewGuid().ToString("N"))
$ProjectRoot = Join-Path $TemporaryRoot "project"
$DownloadRoot = Join-Path $TemporaryRoot "downloads"
$ExtractRoot = Join-Path $TemporaryRoot "wry-extracted"
$ArchivePath = Join-Path $DownloadRoot "godot_wry.zip"

New-Item -ItemType Directory -Path $ProjectRoot, $DownloadRoot, $ExtractRoot -Force | Out-Null

$templateRoot = Join-Path $PSScriptRoot "template"
if (-not (Test-Path -LiteralPath $templateRoot -PathType Container)) {
    throw "Spike template folder is missing: $templateRoot"
}

Copy-Item -Path (Join-Path $templateRoot "*") -Destination $ProjectRoot -Recurse -Force
$templateProject = Join-Path $ProjectRoot "project.godot.template"
$projectFile = Join-Path $ProjectRoot "project.godot"
if (-not (Test-Path -LiteralPath $templateProject -PathType Leaf)) {
    throw "project.godot.template is missing from the spike template."
}
Move-Item -LiteralPath $templateProject -Destination $projectFile

Write-Host "Downloading pinned Godot WRY $WryVersion..."
Invoke-WebRequest -Uri $WryUrl -OutFile $ArchivePath -UseBasicParsing

$ActualSha256 = (Get-FileHash -LiteralPath $ArchivePath -Algorithm SHA256).Hash.ToLowerInvariant()
if ($ActualSha256 -ne $ExpectedSha256) {
    throw "WRY archive SHA-256 mismatch. Expected $ExpectedSha256, received $ActualSha256."
}

Expand-Archive -LiteralPath $ArchivePath -DestinationPath $ExtractRoot -Force

$ExtensionFile = Get-ChildItem -LiteralPath $ExtractRoot -Filter "WRY.gdextension" -File -Recurse |
    Select-Object -First 1
if (-not $ExtensionFile) {
    throw "The verified WRY archive does not contain WRY.gdextension."
}
if ($ExtensionFile.Directory.Name -ne "godot_wry") {
    throw "Unexpected WRY archive layout. Expected the extension inside a godot_wry folder."
}

$AddonDestination = Join-Path $ProjectRoot "addons\godot_wry"
New-Item -ItemType Directory -Path $AddonDestination -Force | Out-Null
Copy-Item -Path (Join-Path $ExtensionFile.Directory.FullName "*") -Destination $AddonDestination -Recurse -Force

$WindowsBinary = Join-Path $AddonDestination "bin\x86_64-pc-windows-msvc\godot_wry.dll"
if (-not (Test-Path -LiteralPath $WindowsBinary -PathType Leaf)) {
    throw "The verified WRY package is missing its Windows x86_64 GDExtension binary."
}

Write-Host "WRY archive verified: $ActualSha256"
Write-Host "Temporary spike project: $ProjectRoot"
Write-Host "Opening the isolated WebView host test. Close its window to finish."

& $GodotExecutable --path $ProjectRoot
if ($LASTEXITCODE -ne 0) {
    throw "The Godot spike exited with code $LASTEXITCODE. Temporary project retained at: $ProjectRoot"
}

Write-Host "Spike closed. Temporary project retained at: $ProjectRoot"
