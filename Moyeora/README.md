# 모여라 (Moyeora) — iOS 앱 · Phase 0

SwiftUI + 더미데이터로 만든 모임/정산 앱의 첫 골격.
Firebase 연동 없이 5개 화면이 실제로 동작해요 (탭/네비/투표/정산 계산까지).

## 폴더 구조
```
Moyeora/
├─ MoyeoraApp.swift          # 앱 진입점 + Theme
├─ Models/
│  ├─ Models.swift           # Member, Meeting, Expense 등 데이터 모델
│  ├─ Settlement.swift       # 정산 알고리즘 (최소 송금 횟수)
│  └─ AppStore.swift         # 전역 상태 + 더미데이터 (← 나중에 Firebase로 교체할 계층)
└─ Views/
   ├─ RootTabView.swift      # 탭바 (홈/지난모임/멤버)
   ├─ Components.swift       # 아바타, 카드, 버튼, 칩 등 공용 UI
   ├─ HomeView.swift         # 화면1: 홈
   ├─ CreateMeetingView.swift# 화면2: 모임 만들기
   ├─ MeetingDetailView.swift# 화면3: 모임 상세 (투표/정보/정산 탭)
   ├─ SettlementView.swift   # 화면4: 정산
   └─ PastMeetingsView.swift # 화면5: 지난 모임
```

## Xcode에서 실행하는 법
1. Xcode 열기 → **File ▸ New ▸ Project ▸ iOS App**
2. 옵션: Product Name `Moyeora`, Interface **SwiftUI**, Language **Swift**
3. 생성된 프로젝트에서 기본 `ContentView.swift`와 `___App.swift` 삭제
4. 이 `Moyeora/` 폴더 안의 `.swift` 파일들을 전부 프로젝트로 드래그 (Copy items if needed 체크)
5. ⌘R 로 시뮬레이터 실행

> iOS 16+ 타깃 권장 (`.navigationDestination`, `axis:` TextField 사용).

## 지금 되는 것 (Phase 0 + 1)
- 홈에서 다가오는 모임 / 투표 중 모임 카드 보기
- 새 모임 만들기 (제목·날짜후보·장소후보 입력 → 목록에 추가)
- 모임 상세에서 날짜·장소 투표(내 표 토글), 최다 득표 하이라이트
- **방장 확정**: 최다 득표 날짜·장소로 자동 확정 → status=confirmed
- **참석 토글**: 나도 참석/취소
- 정산 탭: **지출 추가 폼**(결제자·금액·나눠낼 사람), 지출 삭제, **최소 송금** 자동 계산
- **모임 종료** → 지난 모임으로 이동
- 지난 모임 카드, 멤버 목록

## Phase 2 추가분
- **실제 날짜 기반 D-day** — 확정일로부터 "D-3 / D-DAY / D+n" 자동 계산 (`Formatting.swift`)
- **모임 만들기**에서 `DatePicker`로 날짜 후보 선택 → 라벨 자동 생성
- **로컬 알림** — 확정 시 D-3·D-DAY 오전 9시 리마인드 등록, 종료 시 취소 (`NotificationManager.swift`)
- **홈 빈 상태** 처리

## 테스트
- `Tests/SettlementTests.swift` — 정산 알고리즘 XCTest 8종
  (균형/정확한 net/완결성/송금 횟수/반올림/부분 참여/빈 지출)
- Xcode: Test 타깃 추가 → 이 파일 + `Models/Settlement.swift`, `Models/Models.swift` 포함 → ⌘U

## 검증 완료 (이 환경)
이 환경엔 Xcode/Swift가 없어 UI 빌드는 못 하지만, 정산·투표 로직을 Python으로 1:1 포팅해 실행 검증함:
- XCTest 8개 케이스 전부 통과
- **무작위 2,000케이스**(2~6명, 1~5건 지출, 부분 참여 포함) → net 합 0 & 송금 후 전원 잔액 0 ✅
- 전체 Swift 파일 정적 리뷰: 중복 타입/심볼 충돌/미정의 호출 없음 확인

## 알아둘 점
- **UI 빌드 확인은 사한님 맥에서 ⌘B 필요** (이 환경에서 불가). 에러 나면 메시지 그대로 공유 주세요.
- 로컬 알림은 별도 Capability 불필요. 실기기/시뮬레이터에서 첫 실행 시 권한 팝업이 떠요.

## 다음 (Phase 3~, Firebase 단계)
- `AppStore`(더미 계층)를 Firestore 연동으로 교체 — 화면 코드는 그대로
- 그룹 초대 링크/멤버 합류 실제 구현
- 영수증 이미지 업로드(Storage), 정산 "보냈음" 체크 저장
- 실제 송금 딥링크(토스/카카오페이)
