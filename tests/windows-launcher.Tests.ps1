# Run with: pwsh -NoProfile -File tests/windows-launcher.Tests.ps1
$ErrorActionPreference = 'Stop'
$launcher = Join-Path (Split-Path $PSScriptRoot) 'claude-ikinci-hesap/windows-claude-hesap2.ps1'
$caseRoot = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
$prev = @{}
$capture = @{ Launched = $null }
foreach ($name in 'CLAUDE_HESAP2_EXE','CLAUDE_HESAP2_DIR','LOCALAPPDATA','ProgramFiles','USERPROFILE') {
  $prev[$name] = [Environment]::GetEnvironmentVariable($name)
}

function Assert-Equal($Actual, $Expected, $Label) {
  if ($Actual -cne $Expected) { throw "$Label - expected [$Expected] but got [$Actual]" }
}

function Start-Process {
  param([string] $FilePath, [string] $ArgumentList, $ErrorAction)
  $capture.Launched = @($FilePath, $ArgumentList)
}
function Get-AppxPackage { throw 'Unexpected Store lookup' }

try {
  $null = New-Item -ItemType Directory -Path $caseRoot
  $env:LOCALAPPDATA = Join-Path $caseRoot 'local'
  $env:ProgramFiles = $caseRoot
  $env:USERPROFILE = $caseRoot
  $env:CLAUDE_HESAP2_DIR = Join-Path $caseRoot 'second profile'
  $env:CLAUDE_HESAP2_EXE = Join-Path $caseRoot 'env override.exe'
  $manualPath = Join-Path $caseRoot 'manual [literal].exe'
  $autodetectRoot = Join-Path $env:LOCALAPPDATA 'AnthropicClaude'
  $null = New-Item -ItemType Directory -Path $autodetectRoot -Force
  $autodetectPath = Join-Path $autodetectRoot 'claude.exe'
  foreach ($exe in $manualPath,$env:CLAUDE_HESAP2_EXE,$autodetectPath) {
    [IO.File]::WriteAllText($exe, 'Synthetic executable path only, never launched.')
  }

  & $launcher -ClaudePath $manualPath
  Assert-Equal $capture.Launched[0] $manualPath 'Explicit literal path takes priority'
  Assert-Equal $capture.Launched[1] "--user-data-dir=`"$env:CLAUDE_HESAP2_DIR`"" 'Quoting a profile path with spaces'
  Assert-Equal (Test-Path $env:CLAUDE_HESAP2_DIR -PathType Container) $true 'The profile is created'

  & $launcher
  Assert-Equal $capture.Launched[0] $env:CLAUDE_HESAP2_EXE 'Environment override'

  Remove-Item Env:CLAUDE_HESAP2_EXE
  & $launcher
  Assert-Equal $capture.Launched[0] $autodetectPath 'Existing default discovery'

  $env:CLAUDE_HESAP2_DIR = Join-Path $caseRoot 'must not be created'
  $capture.Launched = $null
  try { & $launcher -ClaudePath (Join-Path $caseRoot 'missing.exe') } catch {
    if ($_.Exception.Message -notmatch 'Belirtilen Claude uygulamasi bulunamadi') { throw }
  }
  Assert-Equal $capture.Launched $null 'An invalid override never launches a different executable'
  Assert-Equal (Test-Path $env:CLAUDE_HESAP2_DIR) $false 'An invalid executable does not create a profile'

  Write-Output 'PASS: explicit path, environment override, existing discovery and validation'
} finally {
  foreach ($name in $prev.Keys) { [Environment]::SetEnvironmentVariable($name, $prev[$name]) }
  Remove-Item -LiteralPath $caseRoot -Recurse -Force
}
