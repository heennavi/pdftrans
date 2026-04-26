# PDFMathTranslate - Windows 설치 스크립트 (PowerShell)

$ErrorActionPreference = "Stop"

Write-Host "=== PDFMathTranslate Windows 설치를 시작합니다 ===" -ForegroundColor Cyan

# 1. 관리자 권한 확인 (선택 사항이나 권장)
Write-Host "[1/5] 필수 패키지 관리자 확인 중..." -ForegroundColor Green
if (!(Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Host "winget이 없습니다. 최신 Windows 업데이트 또는 앱 설치 관리자를 확인하세요." -ForegroundColor Red
    exit
}

# 2. Python 설치 확인 및 설치
if (!(Get-Command python -ErrorAction SilentlyContinue)) {
    Write-Host "Python이 없습니다. winget으로 설치를 시도합니다..." -ForegroundColor Yellow
    winget install -e --id Python.Python.3.12 --accept-package-agreements --accept-source-agreements
} else {
    Write-Host "Python이 이미 설치되어 있습니다."
}

# 3. Flutter 설치 확인
if (!(Get-Command flutter -ErrorAction SilentlyContinue)) {
    Write-Host "Flutter가 없습니다. winget으로 설치를 시도합니다..." -ForegroundColor Yellow
    winget install -e --id Flutter.SDK --accept-package-agreements --accept-source-agreements
    Write-Host "Flutter 설치 후 터미널을 다시 열어야 할 수 있습니다." -ForegroundColor Cyan
} else {
    Write-Host "Flutter가 이미 설치되어 있습니다."
}

# 4. Python 가상환경 및 백엔드 설치
Write-Host "[4/5] Python 가상환경 설정 및 백엔드 패키지 설치 중..." -ForegroundColor Green
if (!(Test-Path "venv")) {
    python -m venv venv
}
& ".\venv\Scripts\Activate.ps1"
python -m pip install --upgrade pip
pip install -e .
Deactivate

# 5. Flutter 프론트엔드 설정
Write-Host "[5/5] Flutter GUI 의존성 설정 중..." -ForegroundColor Green
Set-Location .\gui_flutter
flutter pub get
Set-Location ..

Write-Host "=== 모든 설치가 완료되었습니다! ===" -ForegroundColor Cyan
Write-Host "프로그램을 실행하려면 다음 명령어를 입력하세요: .\run_windows.bat" -ForegroundColor Yellow
Write-Host "참고: Windows 데스크톱 실행을 위해 'Visual Studio 2022 (C++를 사용한 데스크톱 개발)'가 설치되어 있어야 합니다." -ForegroundColor Red
