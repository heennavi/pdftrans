# PDFMathTranslate - Windows 독립 실행형 패키지 생성 스크립트

$ErrorActionPreference = "Stop"

Write-Host "=== Windows용 독립 실행형 패키지 생성을 시작합니다 ===" -ForegroundColor Cyan

# 1. Flutter 빌드 (Windows)
Write-Host "[1/4] Flutter GUI 빌드 중..." -ForegroundColor Green
Set-Location .\gui_flutter
flutter build windows --release
Set-Location ..

# 2. 백엔드 바이너리 빌드 (PyInstaller)
Write-Host "[2/4] 백엔드 엔진(PyInstaller) 빌드 중..." -ForegroundColor Green
if (!(Get-Command pyinstaller -ErrorAction SilentlyContinue)) {
    pip install pyinstaller
}
# venv가 있다면 활성화 후 빌드 권장
pyinstaller --onefile --name pdf2zh_backend --noconsole pdf2zh/pdf2zh.py

# 3. 패키지 구성
Write-Host "[3/4] 파일 정리 및 패키징 중..." -ForegroundColor Green
$ReleaseDir = "PDFMathTranslate_Release_Windows"
if (Test-Path $ReleaseDir) { Remove-Item -Recurse -Force $ReleaseDir }
New-Item -ItemType Directory -Path "$ReleaseDir\bin"

# Flutter 빌드 결과물 복사
Copy-Item -Recurse "gui_flutter\build\windows\x64\release\bundle\*" "$ReleaseDir\bin\"

# 백엔드 바이너리 복사
Copy-Item "dist\pdf2zh_backend.exe" "$ReleaseDir\bin\"

# 실행용 배치 파일 생성
@"
@echo off
cd /d "%~dp0"
start bin\gui_flutter.exe
"@ | Out-File -FilePath "$ReleaseDir\실행하기.bat" -Encoding UTF8

# 4. 결과 안내
Write-Host "=== 패키지 생성 완료! ===" -ForegroundColor Cyan
Write-Host "'$ReleaseDir' 폴더를 압축하여 배포하면 됩니다." -ForegroundColor Yellow
Write-Host "이제 사용자는 SDK 없이 '실행하기.bat'만 누르면 됩니다." -ForegroundColor White
