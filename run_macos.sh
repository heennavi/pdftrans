#!/bin/bash

# PDFMathTranslate - macOS 실행 스크립트

# 색상 정의
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}=== PDFMathTranslate GUI를 실행합니다 (macOS) ===${NC}"

# GUI 디렉토리로 이동하여 Flutter 실행
cd gui_flutter
flutter run -d macos
