$ErrorActionPreference = "Stop"
$Root = $PSScriptRoot
$VenvDir = Join-Path $Root ".venv"
$CacheDir = Join-Path $Root ".uv-cache"
$LogsDir = Join-Path $Root "logs"

New-Item -ItemType Directory -Force -Path $CacheDir, $LogsDir | Out-Null

if (-not (Test-Path (Join-Path $VenvDir "Scripts\python.exe"))) {
    python3.13 -m venv $VenvDir
}

$PyExe = Join-Path $VenvDir "Scripts\python.exe"
$UvExe = Join-Path $VenvDir "Scripts\uv.exe"
$env:UV_CACHE_DIR = $CacheDir

& $PyExe -m pip install --no-cache-dir uv
& $UvExe pip install --python $PyExe git+https://github.com/googlecolab/colab-mcp

Write-Host "Setup complete. MCP executable: $(Join-Path $VenvDir 'Scripts\colab-mcp.exe')"
