param(
    [Parameter(Mandatory = $true)]
    [string]$GodotConsolePath
)

$ErrorActionPreference = "Stop"
$GodotConsolePath = (Resolve-Path $GodotConsolePath).Path
$DeliveryRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$ProjectRoot = (Resolve-Path (Join-Path $DeliveryRoot "Game_Project")).Path
$ReportRoot = Join-Path $DeliveryRoot "Build_Reports"
New-Item -ItemType Directory -Force -Path $ReportRoot | Out-Null

$ImportLog = Join-Path $ReportRoot "godot_editor_import.log"
$TestLog = Join-Path $ReportRoot "godot_tests_current.log"
$ReportPath = Join-Path $ReportRoot "V1_WINDOWS_TEST_REPORT.md"
$Version = (& $GodotConsolePath --version 2>&1 | Out-String).Trim()
if ($Version -notmatch '^4\.8(?:\.|$)') {
    throw "Code Realm V1 requires Godot 4.8.x. Detected: $Version"
}

$DependencyScript = Join-Path $PSScriptRoot "prepare_limboai_windows.ps1"
& $DependencyScript
if ($LASTEXITCODE -ne 0) {
    throw "LimboAI Windows dependency preparation failed."
}

$ImportOutput = (& $GodotConsolePath --headless --path $ProjectRoot --editor --import --quit 2>&1 | Out-String)
$ImportExit = $LASTEXITCODE
Set-Content -Path $ImportLog -Value $ImportOutput -Encoding UTF8

$TestOutput = ""
$TestExit = 99
if ($ImportExit -eq 0) {
    $TestOutput = (& $GodotConsolePath --headless --path $ProjectRoot --script "res://tests/test_runner.gd" 2>&1 | Out-String)
    $TestExit = $LASTEXITCODE
    Set-Content -Path $TestLog -Value $TestOutput -Encoding UTF8
}

$Match = [regex]::Match($TestOutput, "TEST_RESULT\s*\|\s*passed=(\d+)\s*\|\s*failed=(\d+)")
$Passed = if ($Match.Success) { [int]$Match.Groups[1].Value } else { -1 }
$Failed = if ($Match.Success) { [int]$Match.Groups[2].Value } else { -1 }
$Overall = ($ImportExit -eq 0) -and ($TestExit -eq 0) -and $Match.Success -and ($Failed -eq 0)
$Result = if ($Overall) { "PASS" } else { "FAIL" }

$Report = @"
# Windows V1 Godot test report

- Engine: $Version
- Target: Windows desktop V1
- Import exit code: $ImportExit
- Test runner exit code: $TestExit
- Passed checks: $Passed
- Failed checks: $Failed
- Overall result: **$Result**

Raw local logs:
- `godot_editor_import.log`
- `godot_tests_current.log`

This covers headless import and automated integration tests only. It does not replace visual gameplay, keyboard/mouse, accessibility, performance, installer, or clean-machine acceptance testing.
"@
Set-Content -Path $ReportPath -Value $Report -Encoding UTF8
Write-Output "V1_WINDOWS_RESULT | import=$ImportExit | tests=$TestExit | passed=$Passed | failed=$Failed"
Write-Output "Report: $ReportPath"
if (-not $Overall) { exit 1 }
exit 0
