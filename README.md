# Brother HL-1210W Native macOS Driver (Apple Silicon)

Apple Silicon(M1/M2/M3/M4+) macOS에서 **Brother HL-1210W** 레이저 프린터를 Rosetta나 구형 Intel 공식 드라이버 없이 네이티브(`arm64`)로 사용하기 위한 CUPS 드라이버 빌드 및 원스톱 설치 저장소입니다.

오픈소스 Brother 레이저 프린터 CUPS 드라이버 **`brlaser 6.2.8`** 소스를 내장하고 있으며, macOS의 SIP(System Integrity Protection)를 끄지 않고 안전한 경로(`/Library/Printers/`)에 설치되도록 구성되어 있습니다.

- **지원 연결**: Wi-Fi (mDNS / IP Socket 9100) 및 USB
- **지원 기능**: A4/Letter 등 용지 크기, 600 dpi, HQ1200 (`1200x600dpi`), 토너 절약, 토너 농도 조절
- **요구 사항**: Apple Silicon Mac, macOS 11 이상, Xcode Command Line Tools (`xcode-select --install`), Homebrew (`cmake` 자동 설치용)

---

## 빠른 설치 (한 줄 명령어)

`git clone` 없이 터미널에 아래 한 줄만 실행하면 `cmake` 설치 → `arm64` 네이티브 빌드 → 검증 → SIP 안전 경로 설치 → Wi-Fi/USB 프린터 자동 탐색 및 등록까지 한 번에 완료됩니다.

```bash
curl -fsSL https://raw.githubusercontent.com/saibi/brother-hl1210w-macos-driver/main/install.sh | bash
```

> **참고**: 마지막 설치 단계에서만 관리자 비밀번호(`sudo`)를 묻습니다.

### 프린터 IP 또는 URI를 직접 지정해 설치하는 경우

자동 탐색(mDNS/USB)이 되지 않는 네트워크 환경이라면 프린터 IP 또는 `lpinfo -v`로 확인한 URI를 인자로 넘길 수 있습니다.

```bash
curl -fsSL https://raw.githubusercontent.com/saibi/brother-hl1210w-macos-driver/main/install.sh | bash -s -- socket://192.168.0.50:9100
```

---

## 수동 설치 (`git clone`)

```bash
git clone https://github.com/saibi/brother-hl1210w-macos-driver.git
cd brother-hl1210w-macos-driver
./setup.sh
```

또는 단계별 실행:

```bash
brew install cmake          # cmake가 없는 경우
./scripts/build.sh          # 네이티브 arm64 빌드 및 단위 테스트
./scripts/verify.sh         # PDF -> macOS raster -> Brother 인코딩 파이프라인 검증
sudo ./install-wifi.sh      # 드라이버 설치 및 Wi-Fi/USB 프린터 등록
```

### 시스템 설정 GUI에서 프린터 추가하기

설치 시 `/Library/Printers/PPDs/Contents/Resources/Brother-HL-1210W-brlaser.ppd.gz`에도 PPD가 함께 등록됩니다.

1. **시스템 설정 > 프린터 및 스캐너 > 프린터 추가** 클릭
2. 목록에서 **Brother HL-1210W** 선택 (또는 IP 탭에서 주소 입력)
3. 하단 **사용** 드롭다운 → **소프트웨어 선택...** 클릭
4. `Brother HL-1210W` 선택 후 추가

---

## 테스트 인쇄 및 제거

### 드라이버 및 프린터 큐 제거

```bash
sudo /Library/Printers/BrotherHL1210W/uninstall.sh
sudo rm -f /Library/Printers/PPDs/Contents/Resources/Brother-HL-1210W-brlaser.ppd.gz
```

---

## 설치되는 파일 경로

| 경로 | 설명 |
| :--- | :--- |
| `/Library/Printers/BrotherHL1210W/filter/rastertobrlaser` | Apple Silicon 네이티브 CUPS 래스터 필터 (ad-hoc 서명됨) |
| `/Library/Printers/BrotherHL1210W/Brother-HL-1210W.ppd` | HL-1210W PPD 파일 |
| `/Library/Printers/PPDs/Contents/Resources/Brother-HL-1210W-brlaser.ppd.gz` | macOS 시스템 설정 UI용 압축 PPD |
| `/Library/Printers/BrotherHL1210W/uninstall.sh` | 제거 스크립트 |

---

## 오픈소스 고지 및 라이선스 (Open Source Notice)

이 저장소는 독립적인 오픈소스 프로젝트이며 **Brother Industries, Ltd.와 무관하며 공식 보증을 받지 않습니다.**

이 프로젝트에는 아래 오픈소스 소프트웨어 및 기여가 포함되어 있으며, 전체 저장소는 **GNU General Public License v2.0 or later (`GPL-2.0-or-later`)** 라이선스를 따릅니다.

1. **brlaser (v6.2.8)**
   - 원저작자: Peter De Wachter (`pdewacht/brlaser`)
   - 유지보수 포크: [Owl-Maintain/brlaser](https://github.com/Owl-Maintain/brlaser)
   - 라이선스: GNU General Public License v2.0 or later ([vendor/brlaser/COPYING](vendor/brlaser/COPYING), 상세 내역: [UPSTREAM.md](UPSTREAM.md))
2. **older-brother-macos**
   - 출처: [hbbio/older-brother-macos](https://github.com/hbbio/older-brother-macos)
   - 역할: Apple Silicon macOS용 빌드·검증·패키징 스크립트 기반
   - 라이선스: GNU General Public License v2.0 or later ([LICENSE](LICENSE))

이 소프트웨어는 어떠한 보증도 없이 "있는 그대로(AS IS)" 제공됩니다. 자세한 라이선스 조건은 [LICENSE](LICENSE) 파일을 참조하세요.
