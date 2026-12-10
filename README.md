# LaunchLog

LaunchLog는 최근 우주 발사 기록과 상세 정보를 보여주는 iPhone 앱입니다. SwiftUI로 화면을 만들고, 발사 데이터 조회와 JSON 파싱은 Kotlin Multiplatform의 `shared` 모듈에서 처리합니다.

기존 Xcode 프로젝트에 KMP 모듈을 연결하고, Kotlin에서 가져온 데이터를 SwiftUI에서 표시하는 흐름을 익히기 위해 만든 프로젝트입니다.

## 실행 화면

| 최근 발사 목록 | 발사 상세 |
| :---: | :---: |
| <img src="https://github.com/user-attachments/assets/bfadc3d1-5bda-4d1a-bf52-ea2f10c399cb" width="220"/> | <img src="https://github.com/user-attachments/assets/f5a6d361-b483-4554-af3d-0cbef5f4cad9" width="220"/> |

## 주요 기능

- **최근 발사 목록** · 최근 발사 20건의 이름, 발사 시각, 상태를 확인할 수 있습니다.
- **발사 상세** · 목록에서 발사를 선택하면 발사 기관, 발사대, 임무 설명과 대표 이미지를 볼 수 있습니다. 이미지 출처가 제공되면 함께 표시합니다.
- **실패 처리와 재시도** · 목록이나 상세 조회에 실패하면 화면에서 다시 시도할 수 있습니다. 대표 이미지를 불러오지 못해도 상세 정보는 계속 볼 수 있습니다.

## 기술 구성

| 영역 | 기술 및 역할 |
| --- | --- |
| iOS | Swift, SwiftUI · 화면 구성, 내비게이션, 로딩 및 오류 상태 관리 |
| KMP `shared` | Kotlin Multiplatform, Ktor, kotlinx.serialization · API 호출과 응답 디코딩 |
| iOS 연동 | Kotlin/Native로 빌드한 `Shared` 정적 프레임워크를 Swift에서 `import Shared`로 사용 |
| 테스트 | `kotlin.test`와 Ktor `MockEngine`으로 목록 API 로직 검증, XCTest로 목록 재시도 흐름 검증 |

발사 데이터와 대표 이미지 정보는 [Launch Library 2 API](https://ll.thespacedevs.com/2.3.0/)에서 가져옵니다.

## 데이터 흐름

1. **목록 조회** · SwiftUI 화면이 `Shared`에 최근 발사 목록을 요청합니다. Kotlin은 API 응답을 `LaunchSummary` 목록으로 변환해 SwiftUI에 반환합니다.
2. **상세 조회** · 사용자가 목록에서 발사를 선택하면 SwiftUI가 해당 발사 ID를 `Shared`에 전달합니다. Kotlin은 상세 API를 호출하고 응답을 `LaunchDetail`로 변환합니다.
3. **상세 표시** · SwiftUI가 `LaunchDetail`을 화면에 표시합니다. 대표 이미지 URL이 있으면 `AsyncImage`로 이미지를 불러옵니다.

## 실행 방법

Apple Silicon Mac, Xcode 27과 iOS 27 시뮬레이터, JDK가 필요합니다. JDK는 21을 권장합니다. 현재 앱의 실행 대상은 iPhone입니다.

```bash
git clone --branch develop https://github.com/RaeBaek/LaunchLog.git
cd LaunchLog
open LaunchLog.xcodeproj
```

Xcode에서 `LaunchLog` 스킴과 iPhone 시뮬레이터를 선택한 뒤 `⌘R`로 실행합니다. Xcode 빌드 단계에서 Gradle Wrapper가 `Shared` 프레임워크를 빌드합니다.

## 테스트

### KMP 단위 테스트

Ktor `MockEngine`으로 API 응답을 대체해 최근 발사 응답의 모델 변환, 빈 목록, HTTP 오류 처리를 확인합니다. 저장소 루트에서 실행합니다.

```bash
test_dir="$(mktemp -d /tmp/launchlog-kmp-tests.XXXXXX)"
DERIVED_FILE_DIR="$test_dir" ./gradlew :shared:iosSimulatorArm64Test
```

터미널에서 다른 Xcode가 선택되어 있다면 `DEVELOPER_DIR`에 사용할 Xcode의 `Contents/Developer` 경로를 지정합니다.

### iOS UI 테스트

Xcode에서 `LaunchLog` 스킴과 iPhone 시뮬레이터를 선택하고 `⌘U`로 실행합니다. 첫 목록 요청이 실패해 오류가 표시된 뒤, **다시 시도**를 누르면 목록을 볼 수 있는지 확인합니다.
