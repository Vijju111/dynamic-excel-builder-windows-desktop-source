param(
    [string]$Configuration = "Release",
    [string]$Runtime = "win-x64",
    [string]$Version = "1.0.0"
)

$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
$Frontend = Join-Path $Root "frontend"
$Backend = Join-Path $Root "backend"
$Desktop = Join-Path $Root "desktop\DesktopApp"
$Installer = Join-Path $Root "desktop\installer"
$Release = Join-Path $Root "release"

Write-Host "=== Dynamic Excel Builder Windows Desktop Build ===" -ForegroundColor Green
Write-Host "Root: $Root"

New-Item -ItemType Directory -Force -Path $Release | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $Desktop "app\frontend") | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $Desktop "app\backend") | Out-Null

Write-Host "\n[1/5] Building React frontend for desktop..." -ForegroundColor Cyan
Push-Location $Frontend
$env:VITE_API_BASE = "http://127.0.0.1:8765"
npm install
npm run build
Pop-Location

Write-Host "\n[2/5] Copying frontend dist into WPF app..." -ForegroundColor Cyan
$DesktopFrontend = Join-Path $Desktop "app\frontend"
Remove-Item $DesktopFrontend -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force -Path $DesktopFrontend | Out-Null
Copy-Item (Join-Path $Frontend "dist\*") $DesktopFrontend -Recurse -Force

Write-Host "\n[3/5] Building FastAPI backend executable with PyInstaller..." -ForegroundColor Cyan
Push-Location $Backend
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
python -m pip install pyinstaller
pyinstaller --clean --noconfirm --onefile --name dynamic-excel-backend `
  --collect-all fastapi `
  --collect-all starlette `
  --collect-all pydantic `
  --collect-all uvicorn `
  --collect-all pandas `
  --collect-all openpyxl `
  --collect-all xlsxwriter `
  --collect-all xlrd `
  --collect-all reportlab `
  main.py
Pop-Location

Write-Host "\n[4/5] Copying backend executable into WPF app..." -ForegroundColor Cyan
$DesktopBackend = Join-Path $Desktop "app\backend"
Remove-Item $DesktopBackend -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force -Path $DesktopBackend | Out-Null
Copy-Item (Join-Path $Backend "dist\dynamic-excel-backend.exe") $DesktopBackend -Force

Write-Host "\n[5/5] Publishing WPF desktop app..." -ForegroundColor Cyan
Push-Location $Desktop
dotnet restore
dotnet publish -c $Configuration -r $Runtime --self-contained true /p:PublishSingleFile=false /p:Version=$Version
Pop-Location

$PublishDir = Join-Path $Desktop "bin\$Configuration\net8.0-windows\$Runtime\publish"
$FinalAppDir = Join-Path $Release "DynamicExcelBuilder-$Version-$Runtime"
Remove-Item $FinalAppDir -Recurse -Force -ErrorAction SilentlyContinue
Copy-Item $PublishDir $FinalAppDir -Recurse -Force

Write-Host "\nDesktop app folder created:" -ForegroundColor Green
Write-Host $FinalAppDir

# Optional installer build if Inno Setup is installed.
$IsccPaths = @(
  "C:\Program Files (x86)\Inno Setup 6\ISCC.exe",
  "C:\Program Files\Inno Setup 6\ISCC.exe"
)
$Iscc = $IsccPaths | Where-Object { Test-Path $_ } | Select-Object -First 1
if ($Iscc) {
    Write-Host "\nBuilding installer with Inno Setup..." -ForegroundColor Cyan
    & $Iscc (Join-Path $Installer "DynamicExcelBuilder.iss") /DMyAppVersion=$Version /DSourceDir=$FinalAppDir /DOutputDir=$Release
    Write-Host "Installer created in release folder." -ForegroundColor Green
} else {
    Write-Host "\nInno Setup not found. Skipping installer." -ForegroundColor Yellow
    Write-Host "Install Inno Setup 6 and rerun this script to generate Setup.exe."
}

Write-Host "\nDONE" -ForegroundColor Green
