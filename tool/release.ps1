# ===== PRAKTIKUM 12 (Kode 13.5 - Tugas Mandiri 13.5.1): SKRIP QUALITY GATE & BUILD RELEASE =====
# Jalankan dengan: powershell -ExecutionPolicy Bypass -File tool/release.ps1

function Step($cmd) {
    Write-Host ">> $cmd"
    Invoke-Expression $cmd
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Gagal: $cmd"
        exit 1
    }
}

Step 'flutter analyze'
Step 'flutter test'
Step 'flutter build appbundle --release'

Write-Host "Build selesai: build/app/outputs/bundle/release/app-release.aab"
