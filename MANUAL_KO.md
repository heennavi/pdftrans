# PDFMathTranslate 사용 설명서 (Linux, macOS, Windows)

본 프로그램은 레이아웃을 유지하면서 과학 논문 및 PDF 문서를 번역하는 도구입니다. 리눅스(Ubuntu), macOS, 그리고 윈도우(Windows) 환경에서 쉽게 설치하고 사용할 수 있도록 최적화되었습니다.

---

## 0. 새로운 컴퓨터에서 설치하기 (New Machine)

아직 프로그램이 없는 새로운 환경이라면 아래 순서대로 진행하세요:

1.  **패키지 다운로드**: `PDFMathTranslate_Total_Package.tar.gz` 파일을 다운로드하여 설치할 위치로 복사합니다.
2.  **압축 해제**: 
    *   (Linux/macOS) `tar -xzvf PDFMathTranslate_Total_Package.tar.gz`
    *   (Windows) 반디집, 7-Zip 등으로 압축 해제

### 🐧 리눅스 (Ubuntu)
*   **설치**: `bash install.sh`
*   **실행**: `bash run.sh`

### 🍎 macOS
*   **설치**: `bash install_macos.sh`
*   **실행**: `bash run_macos.sh`
    *(참고: Xcode 설치 필수)*

### 🪟 윈도우 (Windows)
*   **설치**: PowerShell을 열고 `.\install_windows.ps1` 실행
*   **실행**: `.\run_windows.bat` 더블 클릭
    *(참고: Visual Studio 2022 C++ 데스크톱 개발 환경 필수)*

---

## 1. 주요 기능 및 사용법

### 📄 PDF 번역
1.  **파일 선택**: GUI 화면에서 번역할 PDF 파일을 드래그하거나 선택합니다.
2.  **언어 설정**: 
    *   `Source Language`: 원본 문서의 언어 (기본값: 자동 감지)
    *   `Target Language`: 번역될 언어 (한국어: `ko`, 중국어: `zh` 등)
3.  **번역 시작**: `Translate` 버튼을 누르면 번역이 시작됩니다.

### 🖼️ 레이아웃 유지
*   수식, 도표, 이미지의 위치를 그대로 유지하며 텍스트만 번역합니다.
*   번역이 완료되면 원본 파일명 뒤에 `-dual` (이중 언어) 또는 `-mono` (단일 언어)가 붙은 결과물이 생성됩니다.

---

## 2. 문제 해결 (Troubleshooting)

*   **윈도우 실행 정책**: PowerShell 스크립트 실행이 제한된 경우, `Set-ExecutionPolicy RemoteSigned -Scope CurrentUser` 명령어를 입력하세요.
*   **환경 확인**: 각 운영체제의 전용 설치 스크립트(`install_*.sh/ps1`)는 Python과 Flutter가 없는 경우 자동으로 설치를 시도하거나 안내합니다.

---

**PDFMathTranslate**와 함께 편리한 연구 및 학습 되시기 바랍니다!
