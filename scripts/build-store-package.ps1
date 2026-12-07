# ==========================================
# LEDGERLY - MICROSOFT STORE X64 PACKAGE
# Build MSIX + Create ZIP submission folder
# ==========================================

$ErrorActionPreference = "Stop"

$ProjectPath = Get-Location
$BuildPath = Join-Path $ProjectPath "build"
$WindowsBuild = Join-Path $BuildPath "windows\x64\runner\Release"
$PackageFolder = Join-Path $BuildPath "Ledgerly-Store-Package"
$ZipFile = Join-Path $BuildPath "Ledgerly-Store-Package.zip"

function Run-Step {
    param([string]$Description, [scriptblock]$Command)

    Write-Host "`n====================================" -ForegroundColor Cyan
    Write-Host $Description -ForegroundColor Cyan
    Write-Host "====================================" -ForegroundColor Cyan

    & $Command

    if ($LASTEXITCODE -ne 0) {
        throw "FAILED: $Description. Stop and fix the error."
    }
}

try {
    # 1. Verify project
    if (!(Test-Path ".\pubspec.yaml")) {
        throw "Open the Ledgerly Flutter project folder first."
    }

    # 2. Clean project
    Run-Step "Cleaning Flutter project" {
        flutter clean
    }

    # 3. Get dependencies
    Run-Step "Installing dependencies" {
        flutter pub get
    }

    # 3.5. Generate brand assets and valid Windows ICO before building
    Run-Step "Generating brand assets and app icons" {
        dart run scripts/generate_store_branding.dart
        dart run flutter_launcher_icons
    }

    # 4. Analyze source code
    Run-Step "Analyzing Flutter code" {
        flutter analyze
    }

    # 5. Run automated tests
    Run-Step "Running Flutter tests" {
        flutter test
    }

    # 6. Build Windows x64 release
    Run-Step "Building Windows x64 release" {
        flutter build windows --release
    }

    if (!(Test-Path $WindowsBuild)) {
        throw "Windows x64 release folder was not found."
    }

    # 7. Generate Microsoft Store MSIX
    Run-Step "Generating Microsoft Store MSIX" {
        dart run msix:create
    }

    # 8. Find generated MSIX
    $MsixFiles = @(
        Get-ChildItem $BuildPath -Recurse -Filter "*.msix" -File |
        Where-Object { $_.FullName -notlike "$PackageFolder\*" }
    )

    if ($MsixFiles.Count -eq 0) {
        throw "No MSIX package was generated."
    }

    if ($MsixFiles.Count -gt 1) {
        throw "Multiple MSIX files found. Check the build folder and remove ambiguity."
    }

    $Msix = $MsixFiles[0]

    # 9. Create clean ZIP staging folder
    if (Test-Path $PackageFolder) {
        Remove-Item $PackageFolder -Recurse -Force
    }

    New-Item -ItemType Directory -Path $PackageFolder -Force | Out-Null

    # 10. Copy MSIX into submission folder
    Copy-Item $Msix.FullName -Destination $PackageFolder

    # 11. Create ZIP package
    if (Test-Path $ZipFile) {
        Remove-Item $ZipFile -Force
    }

    Compress-Archive `
        -Path "$PackageFolder\*" `
        -DestinationPath $ZipFile `
        -CompressionLevel Optimal

    # 12. Verify ZIP
    if (!(Test-Path $ZipFile)) {
        throw "ZIP creation failed."
    }

    $ZipInfo = Get-Item $ZipFile

    # 13. Final report
    Write-Host "`n====================================" -ForegroundColor Green
    Write-Host "LEDGERLY PACKAGING COMPLETED" -ForegroundColor Green
    Write-Host "====================================" -ForegroundColor Green

    Write-Host "Architecture: Windows x64"
    Write-Host "MSIX package: $($Msix.FullName)"
    Write-Host "ZIP package: $ZipFile"
    Write-Host "ZIP size: $([math]::Round($ZipInfo.Length / 1MB, 2)) MB"

    Write-Host "`nOpening output folder..." -ForegroundColor Yellow
    Invoke-Item $PackageFolder

    Write-Host "`nYour ZIP is ready for inspection." -ForegroundColor Green
}
catch {
    Write-Host "`nPACKAGING FAILED: $_" -ForegroundColor Red
    exit 1
}
