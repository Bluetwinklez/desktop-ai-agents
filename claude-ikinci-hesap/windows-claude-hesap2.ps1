# 2. Claude hesabi icin ayri pencere (ayri oturum/veri klasoru)
[CmdletBinding()]
param([string] $ClaudePath = $env:CLAUDE_HESAP2_EXE)

$exe = $null
if ($ClaudePath) {
  if ([IO.Path]::GetExtension($ClaudePath) -ne '.exe' -or -not (Test-Path -LiteralPath $ClaudePath -PathType Leaf)) {
    Write-Error "Belirtilen Claude uygulamasi bulunamadi: $ClaudePath"
    exit 1
  }
  $exe = (Get-Item -LiteralPath $ClaudePath -ErrorAction Stop).FullName
} else {
  foreach ($root in @("$env:LOCALAPPDATA\AnthropicClaude", "$env:LOCALAPPDATA\Programs\Claude", "$env:ProgramFiles\Claude")) {
    if (Test-Path -LiteralPath $root -PathType Container) {
      $exe = Get-ChildItem -LiteralPath $root -Recurse -File -Filter claude.exe -ErrorAction SilentlyContinue |
             Sort-Object LastWriteTime -Descending | Select-Object -First 1 -ExpandProperty FullName
      if ($exe) { break }
    }
  }
  if (-not $exe) {
    # Store (MSIX) surumu
    $pkg = Get-AppxPackage *Claude* -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($pkg) { $exe = Join-Path $pkg.InstallLocation "app\Claude.exe" }
  }
  if (-not $exe -or -not (Test-Path -LiteralPath $exe -PathType Leaf)) {
    Write-Error 'claude.exe bulunamadi. -ClaudePath "C:\tam\yol\Claude.exe" veya CLAUDE_HESAP2_EXE kullanin.'
    exit 1
  }
}

$data = if ($env:CLAUDE_HESAP2_DIR) { $env:CLAUDE_HESAP2_DIR } else { Join-Path $env:USERPROFILE "claude-hesap2" }
$profilePath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($data)
if ($profilePath -eq [IO.Path]::GetPathRoot($profilePath)) {
  Write-Error "Ayri profil icin kok yerine alt klasor secin: $profilePath"
  exit 1
}
$profileDirectory = [IO.Directory]::CreateDirectory($profilePath)
$profilePath = $profileDirectory.FullName.TrimEnd([IO.Path]::DirectorySeparatorChar, [IO.Path]::AltDirectorySeparatorChar)
Start-Process -FilePath $exe -ArgumentList "--user-data-dir=`"$profilePath`"" -ErrorAction Stop
