# PDFMathTranslate - 통합 패키징 스크립트 (Linux, macOS, Windows)

OUTPUT_FILE="PDFMathTranslate_Total_Package.tar.gz"

echo "패키징을 시작합니다: $OUTPUT_FILE"

# 불필요한 파일 제외하고 압축
tar -czvf "$OUTPUT_FILE" \
    --exclude='.git' \
    --exclude='venv' \
    --exclude='.idea' \
    --exclude='.vscode' \
    --exclude='gui_flutter/build' \
    --exclude='gui_flutter/.dart_tool' \
    --exclude='gui_flutter/.flutter-plugins' \
    --exclude='gui_flutter/.flutter-plugins-dependencies' \
    --exclude='*.tar.gz' \
    .

echo "패키징 완료! 새로운 리눅스, macOS 또는 윈도우 환경으로 '$OUTPUT_FILE' 파일을 복사하여 사용하세요."
