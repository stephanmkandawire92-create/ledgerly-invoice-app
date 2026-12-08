# ==========================================
# LEDGERLY - MSIX MANIFEST VALIDATOR
# ==========================================

$ErrorActionPreference = "Stop"

$ProjectPath = Get-Location
$BuildPath = Join-Path $ProjectPath "build"
$ExtractedPath = Join-Path $BuildPath "msix_extracted"

Write-Host "====================================" -ForegroundColor Cyan
Write-Host "LEDGERLY MSIX PACKAGE VALIDATOR" -ForegroundColor Cyan
Write-Host "====================================" -ForegroundColor Cyan

# Expected identity configuration from pubspec.yaml
$ExpectedIdentityName = "alnessaservicepty.Ledgerlyinvoiceproapp"
$ExpectedPublisher = "CN=3D3D5004-D45D-4EAC-8A29-35AD546780DE"
$ExpectedArchitecture = "x64"

# Find newest generated MSIX package
$MsixFiles = Get-ChildItem $BuildPath -Recurse -Filter "*.msix" -File | Sort-Object LastWriteTime -Descending

if ($MsixFiles.Count -eq 0) {
    Write-Host "FAIL: No MSIX package found in build directory." -ForegroundColor Red
    exit 1
}

$Msix = $MsixFiles[0]
Write-Host "Found MSIX package: $($Msix.FullName)" -ForegroundColor White
Write-Host "File size: $([math]::Round($Msix.Length / 1MB, 2)) MB" -ForegroundColor White

# Extract MSIX (which is a ZIP archive)
if (Test-Path $ExtractedPath) {
    Remove-Item $ExtractedPath -Recurse -Force
}
New-Item -ItemType Directory -Path $ExtractedPath -Force | Out-Null

Expand-Archive -Path $Msix.FullName -DestinationPath $ExtractedPath -Force

$ManifestPath = Join-Path $ExtractedPath "AppxManifest.xml"
if (!(Test-Path $ManifestPath)) {
    Write-Host "FAIL: AppxManifest.xml not found inside the MSIX package." -ForegroundColor Red
    exit 1
}

[xml]$Manifest = Get-Content $ManifestPath

# Extract values from manifest namespaces
$NamespaceManager = New-Object System.Xml.XmlNamespaceManager($Manifest.NameTable)
$NamespaceManager.AddNamespace("m", "http://schemas.microsoft.com/appx/manifest/foundation/windows10")
$NamespaceManager.AddNamespace("uap", "http://schemas.microsoft.com/appx/manifest/uap/windows10")

$PackageNode = $Manifest.Package
$IdentityNode = $PackageNode.Identity
$PropertiesNode = $PackageNode.Properties

$ActualName = $IdentityNode.Name
$ActualPublisher = $IdentityNode.Publisher
$ActualArch = $IdentityNode.ProcessorArchitecture
$ActualVersion = $IdentityNode.Version
$ActualDisplayName = $PropertiesNode.DisplayName

Write-Host "`n--- MANIFEST INSPECTION REPORT ---" -ForegroundColor Cyan
Write-Host "Package DisplayName: $ActualDisplayName" -ForegroundColor Yellow
Write-Host "Package Identity Name: $ActualName" -ForegroundColor White
Write-Host "Package Publisher: $ActualPublisher" -ForegroundColor White
Write-Host "Package Architecture: $ActualArch" -ForegroundColor White
Write-Host "Package Version: $ActualVersion" -ForegroundColor White

$Failed = $false

if ($ActualName -ne $ExpectedIdentityName) {
    Write-Host "FAIL: Identity Name mismatch! Expected: $ExpectedIdentityName, Got: $ActualName" -ForegroundColor Red
    $Failed = $true
} else {
    Write-Host "PASS: Identity Name matches expected configuration." -ForegroundColor Green
}

if ($ActualPublisher -ne $ExpectedPublisher) {
    Write-Host "FAIL: Publisher mismatch! Expected: $ExpectedPublisher, Got: $ActualPublisher" -ForegroundColor Red
    $Failed = $true
} else {
    Write-Host "PASS: Publisher matches expected configuration." -ForegroundColor Green
}

if ($ActualArch -ne $ExpectedArchitecture) {
    Write-Host "FAIL: Architecture mismatch! Expected: $ExpectedArchitecture, Got: $ActualArch" -ForegroundColor Red
    $Failed = $true
} else {
    Write-Host "PASS: Architecture matches expected configuration." -ForegroundColor Green
}

# Note on DisplayName: Microsoft Store requires the display name to match the reserved name in Partner Center.
Write-Host "`n[NOTE] Please verify that DisplayName ('$ActualDisplayName') matches the exact reserved app name in Microsoft Partner Center for Product ID 9P5XLDB79CN5." -ForegroundColor Yellow

if ($Failed) {
    Write-Host "`nVALIDATION FAILED: One or more MSIX manifest checks failed." -ForegroundColor Red
    exit 1
} else {
    Write-Host "`nVALIDATION PASSED: MSIX package structure and identity verified successfully!" -ForegroundColor Green
    exit 0
}
