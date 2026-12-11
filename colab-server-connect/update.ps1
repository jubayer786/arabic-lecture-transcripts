$ErrorActionPreference = "Stop"
$Root = $PSScriptRoot
$env:UV_CACHE_DIR = Join-Path $Root ".uv-cache"
$UvExe = Join-Path $Root ".venv\Scripts\uv.exe"
$PyExe = Join-Path $Root ".venv\Scripts\python.exe"

& $UvExe pip install --python $PyExe --upgrade git+https://github.com/googlecolab/colab-mcp
Write-Host "colab-mcp updated successfully."
