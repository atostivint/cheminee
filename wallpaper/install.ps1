param(
  [string]$WallpaperEnginePath = '',
  [string]$ProjectName = 'burning-logs'
)
$ErrorActionPreference = 'Stop'
# Installe le wallpaper Burning Logs dans Wallpaper Engine (projet web local).
# Usage : powershell -ExecutionPolicy Bypass -File .\install.ps1
#         powershell -ExecutionPolicy Bypass -File .\install.ps1 -WallpaperEnginePath "D:\Steam\steamapps\common\wallpaper_engine"

$here = $PSScriptRoot
$src = Join-Path $here 'burning-logs'
if (-not (Test-Path (Join-Path $src 'project.json'))) {
  & (Join-Path $here 'build.ps1')
}

function Find-WallpaperEngine {
  $cands = @()
  try {
    $steam = (Get-ItemProperty 'HKCU:\Software\Valve\Steam' -ErrorAction Stop).SteamPath
    if ($steam) {
      $cands += (Join-Path $steam 'steamapps\common\wallpaper_engine')
      $vdf = Join-Path $steam 'steamapps\libraryfolders.vdf'
      if (Test-Path $vdf) {
        foreach ($m in [regex]::Matches((Get-Content -Raw $vdf), '"path"\s+"([^"]+)"')) {
          $lib = $m.Groups[1].Value -replace '\\\\', '\'
          $cands += (Join-Path $lib 'steamapps\common\wallpaper_engine')
        }
      }
    }
  } catch {}
  $cands += 'C:\Program Files (x86)\Steam\steamapps\common\wallpaper_engine'
  $cands += 'C:\Program Files\Steam\steamapps\common\wallpaper_engine'
  foreach ($c in $cands) {
    if (Test-Path (Join-Path $c 'wallpaper32.exe')) { return $c }
  }
  return $null
}

if ($WallpaperEnginePath) {
  $we = $WallpaperEnginePath
  if (-not (Test-Path (Join-Path $we 'wallpaper32.exe'))) {
    throw "Wallpaper Engine introuvable dans : $we"
  }
} else {
  $we = Find-WallpaperEngine
  if (-not $we) {
    throw "Wallpaper Engine n'a pas ete trouve. Verifier l'installation Steam, ou relancer avec -WallpaperEnginePath <dossier wallpaper_engine>."
  }
}

$target = Join-Path $we ('projects\myprojects\' + $ProjectName)
try {
  if (Test-Path $target) { Remove-Item -Recurse -Force $target }
  New-Item -ItemType Directory -Force -Path $target | Out-Null
  Copy-Item -Recurse -Force (Join-Path $src '*') $target
} catch {
  throw "Impossible d'ecrire dans $target. Relancer PowerShell en administrateur, ou copier le dossier wallpaper\burning-logs manuellement dans projects\myprojects\$ProjectName. Detail : $($_.Exception.Message)"
}

Write-Host "Wallpaper Engine : $we"
Write-Host "Projet installe  : $target"
Write-Host "Relancer Wallpaper Engine, puis onglet Installed -> Burning Logs -> Apply."
