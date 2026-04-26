#!/bin/bash

# PDFMathTranslate - Linux 한 번에 설치 스크립트 (Ubuntu 24.04 권장)

# 색상 정의
GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}=== PDFMathTranslate 원클릭 설치를 시작합니다 ===${NC}"

# 1. 시스템 의존성 설치
echo -e "${GREEN}[1/4] 시스템 필수 패키지 및 Python 가상환경 도구 설치 중...${NC}"
sudo apt-get update
sudo apt-get install -y clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev libstdc++-12-dev python3-venv python3-pip

# 2. Flutter 설치 여부 확인
echo -e "${GREEN}[2/4] Flutter 환경 확인 중...${NC}"
if ! command -v flutter &> /dev/null
then
    echo -e "${RED}Flutter가 설치되어 있지 않습니다.${NC}"
    echo -n "Flutter를 자동으로 설치하시겠습니까? (snap 사용) (y/n): "
    read -r install_flutter
    if [ "$install_flutter" = "y" ]; then
        echo "Flutter SDK 설치 중 (시간이 다소 소요될 수 있습니다)..."
        sudo snap install flutter --classic
        flutter doctor
    else
        echo -e "${RED}Flutter 설치를 건너뜁니다. GUI 실행을 위해 수동으로 설치해 주세요.${NC}"
    fi
else
    echo -e "Flutter가 이미 설치되어 있습니다: $(flutter --version | head -n 1)"
fi

# 3. Python 가상환경 및 백엔드 설치
echo -e "${GREEN}[3/4] Python 가상환경 설정 및 백엔드 패키지 설치 중...${NC}"
if [ ! -d "venv" ]; then
    python3 -m venv venv
fi
source venv/bin/activate
pip install --upgrade pip
pip install -e .
deactivate

# 4. Flutter 프론트엔드 설정
echo -e "${GREEN}[4/4] Flutter GUI 의존성 설정 중...${NC}"
cd gui_flutter
flutter pub get
cd ..

echo -e "${BLUE}=== 모든 설치가 완료되었습니다! ===${NC}"
echo -e "프로그램을 실행하려면 다음 명령어를 입력하세요: ${BLUE}bash run.sh${NC}"
