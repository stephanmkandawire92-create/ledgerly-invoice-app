Write-Host "Building Ledgerly Windows Release..." -ForegroundColor Cyan
flutter build windows --release

Write-Host "Generating Microsoft Store MSIX Package..." -ForegroundColor Cyan
dart run msix:create

Write-Host "MSIX Package generation complete!" -ForegroundColor Green
Write-Host "Your .msix installer is located in build/windows/runner/releases/" -ForegroundColor Yellow
