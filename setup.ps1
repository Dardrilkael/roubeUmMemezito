# One-command Windows setup for Roube um Memezito.
[CmdletBinding()]
param(
    [string]$ProjectPath = $PSScriptRoot,
    [switch]$NoLaunch
)

$ErrorActionPreference = "Stop"
$ProjectPath = [System.IO.Path]::GetFullPath($ProjectPath)

function Step([string]$Text) {
    Write-Host ([Environment]::NewLine + "==> " + $Text) -ForegroundColor Cyan
}

if (-not (Test-Path (Join-Path $ProjectPath "default.project.json"))) {
    throw "default.project.json was not found in $ProjectPath"
}
if (-not (Test-Path (Join-Path $ProjectPath "src/server/Main.server.lua"))) {
    throw "src/server/Main.server.lua is missing."
}
if (-not (Test-Path (Join-Path $ProjectPath "src/client/HUD.client.lua"))) {
    throw "src/client/HUD.client.lua is missing."
}

$serverSource = Get-Content -LiteralPath (Join-Path $ProjectPath "src/server/Main.server.lua") -Raw
$serverHeader = $serverSource.TrimStart()
if (-not $serverHeader.StartsWith("-- ROUBE UM MEMEZITO")) {
    throw "Main.server.lua does not have the expected single-line header."
}
if (-not $serverSource.Contains("SERVER SCRIPT BOOTED - 2026-12-29-header-fix-1")) {
    throw "Main.server.lua is missing the expected runtime build marker. Run git pull before building."
}

Step "Checking Rokit"
$rokit = Get-Command rokit -ErrorAction SilentlyContinue
if (-not $rokit) {
    Step "Installing Rokit"
    $installer = Invoke-RestMethod "https://raw.githubusercontent.com/rojo-rbx/rokit/main/scripts/install.ps1"
    Invoke-Expression $installer
    $env:Path = [Environment]::GetEnvironmentVariable("Path", "Machine") + ";" +
        [Environment]::GetEnvironmentVariable("Path", "User")
    $rokit = Get-Command rokit -ErrorAction SilentlyContinue
}
if (-not $rokit) {
    throw "Rokit is not available on PATH. Reopen PowerShell and run setup.ps1 again."
}

Push-Location $ProjectPath
try {
    Step "Installing pinned Rojo version"
    & $rokit.Source install
    if ($LASTEXITCODE -ne 0) { throw "rokit install failed with exit code $LASTEXITCODE." }

    $env:Path = [Environment]::GetEnvironmentVariable("Path", "Machine") + ";" +
        [Environment]::GetEnvironmentVariable("Path", "User")
    $rojo = Get-Command rojo -ErrorAction SilentlyContinue
    if (-not $rojo) {
        $rokitBin = Join-Path $HOME ".rokit\bin"
        if (Test-Path (Join-Path $rokitBin "rojo.exe")) {
            $env:Path = "$rokitBin;$env:Path"
            $rojo = Get-Command rojo -ErrorAction SilentlyContinue
        }
    }
    if (-not $rojo) { throw "Rojo was not found after rokit install." }

    Step "Installing Rojo Studio plugin"
    & $rojo.Source plugin install
    if ($LASTEXITCODE -ne 0) { throw "rojo plugin install failed with exit code $LASTEXITCODE." }

    Step "Building Roblox place"
    $placeFile = Join-Path $ProjectPath "RoubeUmMemezito.rbxlx"
    & $rojo.Source build -o $placeFile
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path $placeFile)) {
        throw "Rojo failed to build RoubeUmMemezito.rbxlx."
    }
}
finally {
    Pop-Location
}

Write-Host ("Build successful: " + (Join-Path $ProjectPath "RoubeUmMemezito.rbxlx")) -ForegroundColor Green
if ($NoLaunch) { exit 0 }

Step "Finding Roblox Studio"
$versions = Join-Path $env:LOCALAPPDATA "Roblox\Versions"
$studio = Get-ChildItem -Path $versions -Filter "RobloxStudioBeta.exe" -File -Recurse -ErrorAction SilentlyContinue |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1 -ExpandProperty FullName
if (-not $studio) {
    Write-Warning "Roblox Studio was not found. Open the generated .rbxlx file manually."
    exit 0
}

Step "Opening generated place in Roblox Studio"
$placeFile = Join-Path $ProjectPath "RoubeUmMemezito.rbxlx"
Start-Process -FilePath $studio -ArgumentList @("--task", "EditFile", "--localPlaceFile", ('"' + $placeFile + '"'))
Write-Host "Studio opened. Press Play to execute the server script and generate the map." -ForegroundColor Green
