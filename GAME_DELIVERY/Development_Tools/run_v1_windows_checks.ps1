param(
    [Parameter(Mandatory = $true)]
    [Alias("GodotPath")]
    [string]$GodotConsolePath
)

$ErrorActionPreference = "Stop"
$GodotConsolePath = (Resolve-Path -LiteralPath $GodotConsolePath).Path
$DeliveryRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$ProjectRoot = (Resolve-Path (Join-Path $DeliveryRoot "Game_Project")).Path
$ReportRoot = Join-Path $DeliveryRoot "Build_Reports"
New-Item -ItemType Directory -Force -Path $ReportRoot | Out-Null

$ImportLog = Join-Path $ReportRoot "godot_editor_import.log"
$TestLog = Join-Path $ReportRoot "godot_tests_current.log"
$VersionLog = Join-Path $ReportRoot "godot_version.log"
$ReportPath = Join-Path $ReportRoot "V1_WINDOWS_TEST_REPORT.md"

$VersionOutput = (& $GodotConsolePath --headless --version 2>&1 | Out-String).Trim()
$VersionExit = $LASTEXITCODE
Set-Content -Path $VersionLog -Value $VersionOutput -Encoding UTF8
if ($VersionExit -ne 0 -or $VersionOutput -notmatch '^4\.8(?:\.|$)') {
    throw "Code Realm V1 requires Godot 4.8.x. Detected output: '$VersionOutput' (exit $VersionExit)"
}

$DependencyScript = Join-Path $PSScriptRoot "prepare_limboai_windows.ps1"
& $DependencyScript
if (-not $?) {
    throw "LimboAI Windows dependency preparation failed."
}

$ImportOutput = (& $GodotConsolePath --headless --path $ProjectRoot --editor --import --quit --log-file $ImportLog 2>&1 | Out-String)
$ImportExit = $LASTEXITCODE
if ($ImportOutput) {
    Add-Content -Path $ImportLog -Value $ImportOutput -Encoding UTF8
}
$ImportFileOutput = if (Test-Path -LiteralPath $ImportLog) { Get-Content -LiteralPath $ImportLog -Raw } else { "" }
$ImportCombined = $ImportOutput + [Environment]::NewLine + $ImportFileOutput
$ImportHasErrors = $ImportCombined -match '(?im)^(ERROR:|SCRIPT ERROR:)|Failed to load GDExtension|Could not load library'

$TestOutput = ""
$TestExit = 99
if ($ImportExit -eq 0 -and -not $ImportHasErrors) {
    $TestOutput = (& $GodotConsolePath --headless --path $ProjectRoot --script "res://tests/test_runner.gd" --log-file $TestLog 2>&1 | Out-String)
    $TestExit = $LASTEXITCODE
    if ($TestOutput) {
        Add-Content -Path $TestLog -Value $TestOutput -Encoding UTF8
    }
}
$TestFileOutput = if (Test-Path -LiteralPath $TestLog) { Get-Content -LiteralPath $TestLog -Raw } else { "" }
$CombinedTestOutput = $TestOutput + [Environment]::NewLine + $TestFileOutput
$Match = [regex]::Match($CombinedTestOutput, "TEST_RESULT\s*\|\s*passed=(\d+)\s*\|\s*failed=(\d+)")
$Passed = if ($Match.Success) { [int]$Match.Groups[1].Value } else { -1 }
$Failed = if ($Match.Success) { [int]$Match.Groups[2].Value } else { -1 }

$Overall = ($ImportExit -eq 0) -and (-not $ImportHasErrors) -and ($TestExit -eq 0) -and $Match.Success -and ($Failed -eq 0)
$Result = if ($Overall) { "PASS" } else { "FAIL" }

$Report = @"
# Windows V1 Godot validation report

- Engine: $VersionOutput
- Target: Windows x86_64 desktop V1
- LimboAI: v1.9.0; pinned archive SHA-256 is checked by prepare_limboai_windows.ps1
- Import exit code: $ImportExit
- Import log contains errors: $ImportHasErrors
- Test runner exit code: $TestExit
- Passed checks: $Passed
- Failed checks: $Failed
- Overall result: **$Result**

Raw logs:
- godot_version.log
- godot_editor_import.log
- godot_tests_current.log

This validation is necessary but not sufficient for final release. The Windows build pipeline separately exports the game, launches the exported build, installs and launches the NSIS installer output, and tests uninstallation. Manual visual gameplay and clean-machine acceptance remain required.
"@
Set-Content -Path $ReportPath -Value $Report -Encoding UTF8
Write-Output "V1_WINDOWS_RESULT | import=$ImportExit | import_errors=$ImportHasErrors | tests=$TestExit | passed=$Passed | failed=$Failed"
Write-Output "Report: $ReportPath"

if (-not $Overall) {
    throw "Windows V1 Godot validation failed. Review $ImportLog and $TestLog."
}
