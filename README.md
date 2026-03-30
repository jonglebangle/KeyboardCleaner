# KeyboardCleaner

macOS 키보드 청소를 위한 입력 잠금 유틸리티입니다.

키보드를 닦는 동안 모든 키 입력을 차단하는 전체화면 오버레이를 띄워, 의도치 않은 입력 없이 안심하고 청소할 수 있습니다.

## Features

- **메뉴바 상주 앱** — Dock에 표시되지 않고, 메뉴바 키보드 아이콘으로만 동작합니다.
- **완전한 키 입력 차단** — 일반 키뿐만 아니라 미디어 키, fn 키, 밝기/볼륨 키까지 모두 차단합니다. `CGEventTap`을 사용하여 시스템 레벨에서 이벤트를 가로챕니다.
- **전체화면 오버레이 UI** — 반투명 블러 배경 위에 청소 상태를 표시하는 카드 UI가 나타납니다. SwiftUI로 구현되어 있습니다.
- **60초 자동 잠금 해제** — 청소 시작 후 60초가 지나면 자동으로 잠금이 해제됩니다. 남은 시간이 화면에 표시됩니다.
- **ESC 5초 홀드로 수동 해제** — 급하게 해제가 필요할 때 ESC 키를 5초간 누르고 있으면 원형 프로그레스바와 함께 잠금이 해제됩니다.
- **오버레이 내 메뉴** — 오버레이 카드를 클릭하면 "Continue Cleaning", "Unlock Keyboard", "Quit App" 메뉴가 나타납니다.
- **멀티 디스플레이 지원** — 연결된 모든 모니터에 오버레이가 동시에 표시됩니다.

## Requirements

- macOS 13.0 (Ventura) 이상
- **Accessibility 권한 필수** — 키보드 입력을 차단하기 위해 시스템의 손쉬운 사용 권한이 필요합니다. 앱 실행 시 권한이 없으면 안내 다이얼로그가 표시되며, 시스템 설정으로 바로 이동할 수 있습니다.
  - 경로: `시스템 설정 > 개인정보 보호 및 보안 > 손쉬운 사용`

## Build

Swift Package Manager 기반 프로젝트입니다.

```bash
# 릴리스 빌드
swift build -c release

# .app 번들 생성 (Info.plist, 아이콘 포함)
./bundle.sh

# 실행
open KeyboardCleaner.app

# Applications 폴더에 설치
cp -r KeyboardCleaner.app /Applications/
```

## Usage

1. 메뉴바의 ⌨️ 아이콘을 클릭합니다.
2. **Start Cleaning**을 선택하면 전체화면 오버레이가 나타나고 키 입력이 차단됩니다.
3. 키보드를 마음껏 닦아주세요.
4. 잠금 해제 방법:
   - **자동 해제** — 60초 후 자동으로 해제됩니다.
   - **ESC 홀드** — ESC 키를 5초간 누르고 있으면 해제됩니다.
   - **카드 클릭** — 오버레이 카드를 클릭하여 메뉴에서 "Unlock Keyboard"를 선택합니다.

## Project Structure

```
Sources/KeyboardCleaner/
├── main.swift             # 앱 엔트리포인트 (NSApplication 설정)
├── AppDelegate.swift      # 메뉴바 아이템, 클리닝 상태 관리, 타이머
├── OverlayWindow.swift    # 전체화면 오버레이 윈도우 및 SwiftUI 뷰
└── KeyInterceptor.swift   # CGEventTap 기반 키보드 입력 차단
```

## License

MIT
