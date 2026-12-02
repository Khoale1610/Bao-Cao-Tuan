# Script khởi chạy Firebase Storage Emulator (Cách 2 — Miễn phí 100%, không cần gói Blaze)
# Tự động sử dụng OpenJDK 21 đi kèm Android Studio có sẵn trên máy

$jbrPath = "C:\Program Files\Android\Android Studio\jbr"
if (Test-Path "$jbrPath\bin\java.exe") {
    $env:JAVA_HOME = $jbrPath
    $env:PATH = "$jbrPath\bin;$env:PATH"
    Write-Host "Da kich hoat OpenJDK 21 tu Android Studio: $jbrPath" -ForegroundColor Green
} else {
    Write-Host "Canh bao: Khong tim thay JBR cua Android Studio, dung Java mac dinh." -ForegroundColor Yellow
}

Write-Host "Dang khoi dong Firebase Storage Emulator cho project: educloud-notes-demo" -ForegroundColor Cyan
Write-Host "  - Storage Emulator: http://127.0.0.1:9199 (Android Emulator: 10.0.2.2:9199)" -ForegroundColor Cyan
Write-Host "  - Emulator Web UI : http://127.0.0.1:4000/storage" -ForegroundColor Green
Write-Host ""

Set-Location $PSScriptRoot
if (Get-Command firebase -ErrorAction SilentlyContinue) {
    firebase emulators:start --only storage --project educloud-notes-demo
} else {
    npx -y firebase-tools@latest emulators:start --only storage --project educloud-notes-demo
}
