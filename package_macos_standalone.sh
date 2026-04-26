#!/bin/bash

# PDFMathTranslate - macOS 독립 실행형 패키지 생성 스크립트

set -e

echo "=== macOS용 독립 실행형 패키지 생성을 시작합니다 ==="

# 1. Flutter 빌드 (macOS)
echo "[1/4] Flutter GUI 빌드 중..."
cd gui_flutter
flutter build macos --release
cd ..

# 2. 백엔드 바이너리 빌드 (PyInstaller)
echo "[2/4] 백엔드 엔진(PyInstaller) 빌드 중..."
if ! command -v pyinstaller &> /dev/null; then
    pip install pyinstaller
fi
pyinstaller --onefile --name pdf2zh_backend pdf2zh/pdf2zh.py

# 3. 패키지 구성
echo "[3/4] 파일 정리 및 패키징 중..."
RELEASE_DIR="PDFMathTranslate_Release_MacOS"
rm -rf "$RELEASE_DIR"
mkdir -p "$RELEASE_DIR/Contents/MacOS"

# Flutter 빌드 결과물 복사 (.app 번들 구조 활용 권장되나 여기선 간단히 구성)
cp -r gui_flutter/build/macos/Build/Products/Release/gui_flutter.app "$RELEASE_DIR/"
cp dist/pdf2zh_backend "$RELEASE_DIR/gui_flutter.app/Contents/MacOS/"

# 실행용 스크립트 생성
cat <<EOF > "$RELEASE_DIR/실행하기.command"
#!/bin/bash
cd "\$(dirname "\$0")"
open gui_flutter.app
EOF
chmod +x "$RELEASE_DIR/실행하기.command"

# 4. 결과 안내
echo "=== 패키지 생성 완료! ==="
echo "'$RELEASE_DIR' 폴더를 압축하여 배포하면 됩니다."
echo "사용자는 '실행하기.command'를 더블 클릭하여 실행할 수 있습니다."
