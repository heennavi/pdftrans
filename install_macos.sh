#!/bin/bash

# PDFMathTranslate - macOS 한 번에 설치 스크립트

# 색상 정의
GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}=== PDFMathTranslate macOS 설치를 시작합니다 ===${NC}"

# 1. Homebrew 확인 및 설치
echo -e "${GREEN}[1/5] Homebrew 확인 중...${NC}"
if ! command -v brew &> /dev/null
then
    echo -e "${RED}Homebrew가 설치되어 있지 않습니다.${NC}"
    echo -n "Homebrew를 설치하시겠습니까? (y/n): "
    read -r install_brew
    if [ "$install_brew" = "y" ]; then
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
        # 경로 추가 (Intel/Apple Silicon 대응)
        if [[ $(uname -m) == "arm64" ]]; then
            eval "$(/opt/homebrew/bin/brew shellenv)"
        else
            eval "$(/usr/local/bin/brew shellenv)"
        fi
    else
        echo -e "${RED}Homebrew 없이 설치를 계속할 수 없습니다. 중단합니다.${NC}"
        exit 1
    fi
fi

# 2. 필수 패키지 설치
echo -e "${GREEN}[2/5] 필수 패키지 설치 중 (python, git)...${NC}"
brew install python git

# 3. Flutter 설치 여부 확인
echo -e "${GREEN}[3/5] Flutter 환경 확인 중...${NC}"
if ! command -v flutter &> /dev/null
then
    echo -e "${RED}Flutter가 설치되어 있지 않습니다.${NC}"
    echo -n "Flutter를 설치하시겠습니까? (brew cask 사용) (y/n): "
    read -r install_flutter
    if [ "$install_flutter" = "y" ]; then
        brew install --cask flutter
        flutter doctor
    else
        echo -e "${RED}Flutter 설치를 건너뜁니다. GUI 실행을 위해 수동으로 설치해 주세요.${NC}"
    fi
else
    echo -e "Flutter가 이미 설치되어 있습니다."
fi

# 4. Python 가상환경 및 백엔드 설치
echo -e "${GREEN}[4/5] Python 가상환경 설정 및 백엔드 패키지 설치 중...${NC}"
if [ ! -d "venv" ]; then
    python3 -m venv venv
fi
source venv/bin/activate
pip install --upgrade pip
pip install -e .
deactivate

# 5. Flutter 프론트엔드 설정
echo -e "${GREEN}[5/5] Flutter GUI 의존성 설정 중...${NC}"
cd gui_flutter
flutter pub get
cd ..

echo -e "${BLUE}=== 모든 설치가 완료되었습니다! ===${NC}"
echo -e "프로그램을 실행하려면 다음 명령어를 입력하세요: ${BLUE}bash run_macos.sh${NC}"
echo -e "${RED}참고: macOS 데스크톱 실행을 위해 Xcode가 설치되어 있어야 합니다.${NC}"
