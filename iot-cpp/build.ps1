param(
    [switch]$Run
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$binDir = Join-Path $root "build"
New-Item -ItemType Directory -Force -Path $binDir | Out-Null

$exe = Join-Path $binDir "leak_alert_sim.exe"
$inc = Join-Path $root "include"
$srcCore = Join-Path $root "src\leak_alert_core.cpp"
$srcMain = Join-Path $root "src\main.cpp"

Write-Host "Compiling LeakAlert C++17 IoT simulator with g++..."
g++ -std=c++17 -Wall -Wextra -Wpedantic -I"$inc" "$srcCore" "$srcMain" -o "$exe"
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}
Write-Host "Built: $exe"

if ($Run) {
    & "$exe"
}
