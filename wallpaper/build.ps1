$ErrorActionPreference = 'Stop'
# Reconstruit le dossier pret a installer/garder : wallpaper\burning-logs
# (index.html + adaptateur + wasm + music + preview + project.json)
$here = $PSScriptRoot
$repo = Split-Path $here -Parent
$dest = Join-Path $here 'burning-logs'

if (Test-Path $dest) { Remove-Item -Recurse -Force $dest }
New-Item -ItemType Directory -Force -Path $dest | Out-Null

$html = Get-Content -Raw -Encoding UTF8 (Join-Path $repo 'web\index.html')

# 1) Adaptateur charge AVANT le script principal (il plafonne requestAnimationFrame
#    et regle window.__chemineeQuality lus par la page).
$rx = New-Object System.Text.RegularExpressions.Regex('(</noscript>\s*)<script>')
if ($rx.Matches($html).Count -ne 1) { throw 'index.html : point d insertion adaptateur introuvable' }
$adapterTag = '<script src="adapter.js"></script>' + [Environment]::NewLine + '  <script>'
$html = $rx.Replace($html, ('$1' + $adapterTag), 1)

# 2) Resolution interne plafonnee (qualite) au moment de p_init.
$oldInit = 'h = ex.p_init(seed, c[0], c[1], c[2], c[3], window.innerWidth, window.innerHeight);'
if (-not $html.Contains($oldInit)) { throw 'index.html : appel p_init introuvable' }
$newInit = 'var __q = (typeof window.__chemineeQuality === ''number'' && window.__chemineeQuality > 0) ? window.__chemineeQuality : 1; h = ex.p_init(seed, c[0], c[1], c[2], c[3], Math.max(1, Math.round(window.innerWidth * __q)), Math.max(1, Math.round(window.innerHeight * __q)));'
$html = $html.Replace($oldInit, $newInit)

[IO.File]::WriteAllText((Join-Path $dest 'index.html'), $html, (New-Object System.Text.UTF8Encoding($false)))

Copy-Item (Join-Path $here 'adapter.js') $dest
Copy-Item (Join-Path $here 'project.json') $dest
Copy-Item (Join-Path $repo 'web\cheminee.wasm') $dest
if (Test-Path (Join-Path $repo 'web\music')) { Copy-Item -Recurse (Join-Path $repo 'web\music') $dest }

$ff = Get-Command ffmpeg -ErrorAction SilentlyContinue
if ($ff) {
  & ffmpeg -y -loglevel error -i (Join-Path $repo 'web\preview.png') -vf "scale='min(1280,iw)':-2" -q:v 3 (Join-Path $dest 'preview.jpg')
  if ($LASTEXITCODE -ne 0) { throw 'ffmpeg : conversion de preview.png impossible' }
} else {
  Copy-Item (Join-Path $repo 'web\preview.png') (Join-Path $dest 'preview.png')
  $pj = (Get-Content -Raw (Join-Path $dest 'project.json')).Replace('"preview": "preview.jpg"', '"preview": "preview.png"')
  [IO.File]::WriteAllText((Join-Path $dest 'project.json'), $pj, (New-Object System.Text.UTF8Encoding($false)))
}

Write-Host "Dossier wallpaper pret : $dest"
Get-ChildItem $dest | Select-Object Name, Length | Format-Table -AutoSize
