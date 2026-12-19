[CmdletBinding()]
$ErrorActionPreference = "Stop"
$Version = "v1.9.0"
$ExpectedSha256 = "c518d61e2d9e4e8a1224eb2f92181af6ad3f4f407948db5b584e9c1cc435da53"
$ArchiveUrl = "https://github.com/limbonaut/limboai/releases/download/v1.9.0/limboai%2Bv1.9.0.gdextension-4.8.zip"

$DeliveryRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$ProjectRoot = (Resolve-Path (Join-Path $DeliveryRoot "Game_Project")).Path
$AddonRoot = Join-Path $ProjectRoot "addons\limboai"
$BinRoot = Join-Path $AddonRoot "bin"
$EditorDll = Join-Path $BinRoot "liblimboai.windows.editor.x86_64.dll"
$ReleaseDll = Join-Path $BinRoot "liblimboai.windows.template_release.x86_64.dll"
$ExtensionFile = Join-Path $BinRoot "limboai.gdextension"
$VersionFile = Join-Path $AddonRoot "version.txt"

function Test-LimboWindowsInstall {
    if (-not (Test-Path -LiteralPath $EditorDll -PathType Leaf)) { return $false }
    if (-not (Test-Path -LiteralPath $ReleaseDll -PathType Leaf)) { return $false }
    if (-not (Test-Path -LiteralPath $ExtensionFile -PathType Leaf)) { return $false }
    if (-not (Test-Path -LiteralPath $VersionFile -PathType Leaf)) { return $false }
    if ((Get-Content -LiteralPath $VersionFile -Raw).Trim() -ne $Version) { return $false }
    if ((Get-Item -LiteralPath $EditorDll).Length -le 0) { return $false }
    if ((Get-Item -LiteralPath $ReleaseDll).Length -le 0) { return $false }
    $extensionText = Get-Content -LiteralPath $ExtensionFile -Raw
    return (
        $extensionText.Contains("windows.debug.x86_64 = `"res://addons/limboai/bin/liblimboai.windows.editor.x86_64.dll`"") -and
        $extensionText.Contains("windows.release.x86_64 = `"res://addons/limboai/bin/liblimboai.windows.template_release.x86_64.dll`"")
    )
}

$TempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("code-realm-limboai-" + [guid]::NewGuid().ToString("N"))
$ArchivePath = Join-Path $TempRoot "limboai-windows-godot-4.8.zip"
$ExtractRoot = Join-Path $TempRoot "extracted"

try {
    New-Item -ItemType Directory -Force -Path $TempRoot, $ExtractRoot | Out-Null
    Write-Output "Downloading pinned LimboAI $Version Godot 4.8 GDExtension package..."
    Invoke-WebRequest -Uri $ArchiveUrl -OutFile $ArchivePath -UseBasicParsing

    $ActualSha256 = (Get-FileHash -LiteralPath $ArchivePath -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($ActualSha256 -ne $ExpectedSha256) {
        throw "LimboAI archive SHA-256 mismatch. Expected $ExpectedSha256, got $ActualSha256."
    }

    Expand-Archive -LiteralPath $ArchivePath -DestinationPath $ExtractRoot -Force
    $ExtensionCandidates = Get-ChildItem -LiteralPath $ExtractRoot -Filter "limboai.gdextension" -File -Recurse
    $ExtensionCandidate = $ExtensionCandidates | Where-Object {
        $_.FullName -match "[\\/]addons[\\/]limboai[\\/]bin[\\/]limboai\.gdextension$"
    } | Select-Object -First 1
    if ($null -eq $ExtensionCandidate) {
        throw "The verified archive did not contain addons/limboai/bin/limboai.gdextension."
    }

    $SourceAddonRoot = Split-Path (Split-Path $ExtensionCandidate.FullName -Parent) -Parent
    $SourceEditorDll = Join-Path $SourceAddonRoot "bin\liblimboai.windows.editor.x86_64.dll"
    $SourceReleaseDll = Join-Path $SourceAddonRoot "bin\liblimboai.windows.template_release.x86_64.dll"
    if (-not (Test-Path -LiteralPath $SourceEditorDll -PathType Leaf)) {
        throw "Official archive is missing the Windows editor x86_64 library."
    }
    if (-not (Test-Path -LiteralPath $SourceReleaseDll -PathType Leaf)) {
        throw "Official archive is missing the Windows template_release x86_64 library."
    }

    # Compare the installed binaries to the files extracted from the pinned,
    # SHA-256-verified official archive. Do not trust a stale DLL just because it exists.
    $ExpectedEditorDllHash = (Get-FileHash -LiteralPath $SourceEditorDll -Algorithm SHA256).Hash.ToLowerInvariant()
    $ExpectedReleaseDllHash = (Get-FileHash -LiteralPath $SourceReleaseDll -Algorithm SHA256).Hash.ToLowerInvariant()
    $InstalledEditorDllHash = if (Test-Path -LiteralPath $EditorDll -PathType Leaf) { (Get-FileHash -LiteralPath $EditorDll -Algorithm SHA256).Hash.ToLowerInvariant() } else { "" }
    $InstalledReleaseDllHash = if (Test-Path -LiteralPath $ReleaseDll -PathType Leaf) { (Get-FileHash -LiteralPath $ReleaseDll -Algorithm SHA256).Hash.ToLowerInvariant() } else { "" }

    New-Item -ItemType Directory -Force -Path $BinRoot | Out-Null
    if ($InstalledEditorDllHash -ne $ExpectedEditorDllHash) {
        Copy-Item -LiteralPath $SourceEditorDll -Destination $EditorDll -Force
    }
    if ($InstalledReleaseDllHash -ne $ExpectedReleaseDllHash) {
        Copy-Item -LiteralPath $SourceReleaseDll -Destination $ReleaseDll -Force
    }

    if (-not (Test-LimboWindowsInstall)) {
        throw "LimboAI files were copied, but the Windows x86_64 installation did not pass the post-copy checks."
    }
    if ((Get-FileHash -LiteralPath $EditorDll -Algorithm SHA256).Hash.ToLowerInvariant() -ne $ExpectedEditorDllHash) {
        throw "Installed LimboAI editor DLL does not match the verified official archive."
    }
    if ((Get-FileHash -LiteralPath $ReleaseDll -Algorithm SHA256).Hash.ToLowerInvariant() -ne $ExpectedReleaseDllHash) {
        throw "Installed LimboAI release DLL does not match the verified official archive."
    }

    Write-Output "LIMBOAI_WINDOWS_DEPENDENCY=READY | version=$Version | archive_sha256=$ActualSha256 | editor_dll_sha256=$ExpectedEditorDllHash | release_dll_sha256=$ExpectedReleaseDllHash"
    Write-Output "Editor DLL: $EditorDll"
    Write-Output "Release DLL: $ReleaseDll"
}
finally {
    if (Test-Path -LiteralPath $TempRoot) {
        Remove-Item -LiteralPath $TempRoot -Recurse -Force
    }
}
