# Script 1-click chạy nhanh ứng dụng Demo EduCloud Notes trên Chrome (tránh build C++ Windows rất lâu)
Set-Location $PSScriptRoot

# 1. Kiểm tra Firebase Storage Emulator (:9199) đã chạy chưa
$emuRunning = $false
try {
    $tcp = New-Object System.Net.Sockets.TcpClient("127.0.0.1", 9199)
    $tcp.Close()
    $emuRunning = $true
} catch {}

if (-not $emuRunning) {
    Write-Host "Firebase Storage Emulator chua bat -> Dang tu dong mo cua so Emulator..." -ForegroundColor Yellow
    Start-Process powershell -ArgumentList "-NoExit", "-ExecutionPolicy", "Bypass", "-File", "`"$PSScriptRoot\start_storage_emulator.ps1`""
    Write-Host "Cho 5 giay de Storage Emulator san sang..." -ForegroundColor Cyan
    Start-Sleep -Seconds 5
} else {
    Write-Host "Firebase Storage Emulator dang chay san tai http://127.0.0.1:9199 (UI: http://127.0.0.1:4000/storage)" -ForegroundColor Green
}

# 2. Chạy ứng dụng Flutter trên Chrome (nhanh ~10 giay, khong can bien dich C++ Windows)
Write-Host "Dang khoi chay EduCloud Notes tren Chrome..." -ForegroundColor Cyan
flutter run -d chrome
