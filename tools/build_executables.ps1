# Construit les executables autonomes de Burning Logs (page Blood embarquee)
# pour Windows, Linux, macOS et BSD. Necessite Go (cross-compilation sans CGO).
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$launcher = Join-Path $root 'launcher'
$site = Join-Path $launcher 'site'
$dist = Join-Path $root 'dist'
New-Item -ItemType Directory -Force $site, $dist | Out-Null
Copy-Item -Force (Join-Path $root 'web\index.html') (Join-Path $site 'index.html')
Copy-Item -Force (Join-Path $root 'web\cheminee.wasm') (Join-Path $site 'cheminee.wasm')

$targets = @(
    @{ os = 'windows'; arch = 'amd64'; out = 'burning-logs-windows-amd64.exe' },
    @{ os = 'linux';   arch = 'amd64'; out = 'burning-logs-linux-amd64' },
    @{ os = 'linux';   arch = 'arm64'; out = 'burning-logs-linux-arm64' },
    @{ os = 'darwin';  arch = 'amd64'; out = 'burning-logs-macos-amd64' },
    @{ os = 'darwin';  arch = 'arm64'; out = 'burning-logs-macos-arm64' },
    @{ os = 'freebsd'; arch = 'amd64'; out = 'burning-logs-freebsd-amd64' },
    @{ os = 'openbsd'; arch = 'amd64'; out = 'burning-logs-openbsd-amd64' },
    @{ os = 'netbsd';  arch = 'amd64'; out = 'burning-logs-netbsd-amd64' }
)
Push-Location $launcher
try {
    foreach ($t in $targets) {
        $env:GOOS = $t.os; $env:GOARCH = $t.arch; $env:CGO_ENABLED = '0'
        $outPath = Join-Path $dist $t.out
        & go build -trimpath -ldflags '-s -w' -o $outPath .
        if ($LASTEXITCODE -ne 0) { throw "echec build $($t.out)" }
        $size = [math]::Round((Get-Item $outPath).Length / 1MB, 2)
        Write-Host ("ok  {0,-32} {1,6} Mo  ({2}/{3})" -f $t.out, $size, $t.os, $t.arch)
    }
} finally {
    Pop-Location
    Remove-Item Env:GOOS, Env:GOARCH, Env:CGO_ENABLED -ErrorAction SilentlyContinue
}
