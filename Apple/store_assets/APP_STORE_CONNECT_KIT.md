# 천하제일 사과게임 (Supreme Apple 10) — App Store Connect 복붙용 제출 키트

> 모든 스토어 문구는 App Store Connect 유효성 차단 특수문자(이모지, 화살표, 딩뱃 기호 등)를 완전히 제거해 바로 복사-붙여넣기 할 수 있도록 정제했습니다.

---

## 1. 앱 기본 정보 (App Information)

| 항목 | 입력 값 |
| :--- | :--- |
| **번들 ID (Bundle ID)** | `com.beom.appleGame` |
| **SKU** | `supreme-apple-10-ios` |
| **기본 언어** | 한국어 (Korean) |
| **추가 언어** | 영어 (English - U.S.) |
| **카테고리 (Primary / Secondary)** | 게임 (Games) > 퍼즐 (Puzzle) / 캐주얼 (Casual) |
| **연령 등급 (Age Rating)** | `4+` (모든 항목 '없음' 선택) |
| **가격 (Price)** | 무료 (Free) |
| **저작권 (Copyright)** | `2026 Beom` |
| **수출 규정 (Encryption)** | `ITSAppUsesNonExemptEncryption = false` (Info.plist 자동 면제 반영 완료) |
| **Game Center 리더보드 ID 1 (클래식)** | `apple_game_classic_high_score` (형식: 정수 / 높은 점수 우선) |
| **Game Center 리더보드 ID 2 (랭크)** | `apple_game_ranked_clear_time` (형식: 경과 시간 - 1/100초 / 높은 점수 우선) |
| **지원 URL (Support URL)** | GitHub Pages 배포 후 `https://<username>.github.io/<repo>/support.html` |
| **개인정보 처리방침 URL** | GitHub Pages 배포 후 `https://<username>.github.io/<repo>/privacy_policy.html` |

---

## 2. 한국어 (Korean) 스토어 기재 문구

### 앱 이름 (9 / 30자)
```text
천하제일 사과게임
```
*(홈 화면 표시 이름 `CFBundleDisplayName`: 한국어 `천하제일사과` / 영어 `Apple 10`)*

### 부제 (21 / 30자)
```text
가로모드 타임어택 & 60초 랭크 대결
```

### 프로모션 텍스트 (102 / 170자)
```text
17x10 가로모드 원작 감성 그대로! 120초 클래식 모드, 60초 + 콤보 보너스 타임의 Game Center 랭크 모드, 힌트와 되돌리기가 있는 연습 모드까지 모두 즐겨보세요.
```

### 키워드 (67 / 100자)
```text
사과게임,사과,10만들기,숫자퍼즐,두뇌게임,타임어택,랭킹,퍼즐게임,가로게임,콤보,캐주얼,오프라인,암산,아이패드,과일게임
```

### 상세 설명 (4,000자 이내)
```text
드래그 한 번으로 합이 10이 되는 사과를 팡팡 터뜨리세요!
천하제일 사과게임은 원작 17x10 가로모드의 쾌적한 플레이 감각을 iPhone과 iPad에 완벽하게 담아낸 캐주얼 숫자 퍼즐 게임입니다.

[3가지 게임 모드]
1. 클래식 모드 (120초 타임어택)
- 2분 동안 최대한 많은 사과를 지워 최고 점수에 도전하세요.
- 2개, 3개, 4개 이상 조합은 물론 빈칸을 가로지르는 드래그까지 모두 가능합니다.
- 내 로컬 최고 기록과 Apple Game Center 글로벌 리더보드에 점수가 자동 등록됩니다.

2. 랭크 모드 (Game Center 전용 60초 타임 러시)
- 60.0초에서 시작해 사과를 지울 때마다 보너스 시간(+0.2초)을 얻고, 연속 콤보를 이어가면 최대 +1.0초까지 보너스 시간이 커집니다.
- 0.1초 단위 정밀 타이머로 긴장감 넘치는 플레이를 즐기고, 170개 사과를 모두 클리어했을 때 남은 시간으로 전 세계 고수들과 천하제일을 겨뤄보세요.

3. 연습 모드 (시간 무제한)
- 시간 압박 없이 느긋하게 패턴을 익힐 수 있습니다.
- 막힐 때 바로 도와주는 힌트, 실수를 되돌리는 되돌리기(Undo), 남은 사과를 깔끔하게 재정비하는 스마트 셔플 기능을 무료로 제공합니다.

[쾌적한 플레이를 위한 디테일]
- iPhone & iPad 가로모드 전용 최적화: 기기 비율에 맞춰 HUD 위치를 자동 조정해 사과 터치 영역을 극대화했습니다.
- 상쾌한 마림바 음계 콤보 효과음과 진동(햅틱) 피드백을 지원합니다.
- 드래그 합계 표시 ON/OFF, 효과음/진동 설정, 한국어/영어 언어 전환을 지원합니다.
- 게임 도중 알림이나 전화가 와도 자동으로 일시정지되어 기록을 안전하게 보호합니다.
- 게임 중에는 배너 광고를 노출하지 않아 온전히 퍼즐에만 집중할 수 있습니다.

지금 바로 천하제일 사과게임에서 나의 두뇌 회전 속도와 콤보 실력을 시험해 보세요!
```

### 새로운 기능 (What's New - v1.0.0)
```text
천하제일 사과게임 정식 출시!
- 17x10 가로모드 클래식(120초), 랭크(60초 + 콤보 보너스 시간), 연습(무제한) 3가지 모드
- Apple Game Center 클래식 점수 & 랭크 클리어 시간 리더보드 연동
- iPhone & iPad 반응형 가로 레이아웃, 콤보 사운드 & 햅틱 피드백, 한국어/영어 지원
```

---

## 3. 영어 (English - U.S.) 스토어 기재 문구

### App Name (30 / 30 chars)
```text
Supreme Apple 10 - Rank Puzzle
```

### Subtitle (28 / 30 chars)
```text
17x10 Drag to 10 & Time Rush
```

### Promotional Text (155 / 170 chars)
```text
Authentic 17x10 landscape Apple Game! Master 120s Classic Mode, chase combo bonus seconds in 60s Game Center Ranked Mode, or train freely in Practice Mode.
```

### Keywords (96 / 100 chars)
```text
apple,fruit,box,ten,make10,number,math,puzzle,brain,drag,arcade,combo,ranked,offline,casual,ipad
```

### Description (4,000 chars max)
```text
Drag a rectangle across apples that add up to 10 and watch them pop!
Supreme Apple 10 brings the beloved 17x10 landscape fruit-box puzzle to iPhone and iPad with crisp animations, musical combo chimes, and competitive Game Center rankings.

[3 Distinct Game Modes]
1. Classic Mode (120s Time Attack)
- Clear as many apples as you can in 2 minutes.
- Combine 2, 3, or 4+ apples, even across empty gaps.
- Save your local Top 20 runs and compete on Apple Game Center.

2. Ranked Mode (Game Center 60s Time Rush)
- Start with 60.0 seconds on a 0.1-second precision timer.
- Every clear awards +0.2s bonus time, scaling up to +1.0s per clear as you chain combos!
- Clear all 170 apples and submit your remaining time to the global Ranked Leaderboard.

3. Practice Mode (Unlimited Time)
- Learn patterns at your own pace with zero time pressure.
- Includes Hint highlights, Undo, and Smart Shuffle whenever you want a fresh angle.

[Designed for Smooth Mobile Play]
- Dedicated Landscape Layout for iPhone and iPad: adaptive HUD maximizes apple touch size on every screen.
- Crisp pentatonic marimba combo sound effects and tactile haptic feedback.
- Toggle Live Drag Sum, Sound, Haptics, and Korean/English language anytime in Settings.
- Automatic anti-cheat pause protects your timer whenever a notification or call arrives.
- Zero banner ads during active gameplay so nothing gets in the way of your drags.

Jump in and prove you are the champion of Supreme Apple 10!
```

### What's New (v1.0.0)
```text
Welcome to Supreme Apple 10!
- 17x10 landscape Classic (120s), Ranked (60s + combo bonus time), and Practice (unlimited) modes
- Apple Game Center leaderboards for Classic High Score and Ranked Clear Time
- Adaptive iPhone & iPad layout, combo SFX, haptics, and Korean/English support
```

---

## 4. 앱 개인정보 보호 (App Privacy) 설문 답변 가이드

`ios/Runner/PrivacyInfo.xcprivacy` 및 Google AdMob SDK 구성과 100% 일치하는 답변입니다.

- **데이터 수집 여부**: **예 (Yes)** — 제3자 광고 SDK(Google AdMob) 사용
- **수집 데이터 유형 및 설정**:
  1. **식별자 > 기기 ID (Identifiers > Device ID)**
     - 목적: 타사 광고 (Third-Party Advertising)
     - 사용자 신원 연결: **아니요 (No)**
     - 추적에 사용: **예 (Yes)** *(ATT 동의 시 IDFA 활용)*
  2. **사용 데이터 > 제품 상호 작용 (Usage Data > Product Interaction)**
     - 목적: 타사 광고 (Third-Party Advertising), 분석 (Analytics)
     - 사용자 신원 연결: **아니요 (No)**
     - 추적에 사용: **아니요 (No)**
  3. **진단 > 충돌 데이터 & 성능 데이터 (Diagnostics > Crash Data, Performance Data)**
     - 목적: 앱 기능 (App Functionality)
     - 사용자 신원 연결: **아니요 (No)**
     - 추적에 사용: **아니요 (No)**

---

## 5. 앱 심사 정보 (App Review Notes)

### English (Copy directly into App Store Connect Review Notes)
```text
Thank you for reviewing Supreme Apple 10!

1. Account & Login:
- No account registration is required. Classic Mode and Practice Mode are immediately playable offline without signing in.
- Ranked Mode and Global Leaderboards use Apple Game Center (optional). Please sign in to a Game Center sandbox/test account on the review device to test Ranked Mode entry and leaderboard submission.

2. Gameplay & Landscape Orientation:
- The app is intentionally designed as a landscape-only puzzle game for both iPhone and iPad to faithfully preserve the original 17x10 apple grid.
- How to test: Tap "Classic Mode" or "Practice Mode", drag a rectangle over any apples summing to 10 (e.g., 3+7 or 2+3+5), and release to clear them. In Practice Mode, tap "Hint" to highlight a valid sum-to-10 move immediately.
- Pausing: Pulling down Notification Center or backgrounding the app automatically pauses the timer and hides the board until the user taps "Resume".

3. Ads & App Tracking Transparency (ATT):
- The app uses Google AdMob for banner ads (displayed only on the Home screen and post-game Score Dialog, never during active gameplay) and a single interstitial ad shown once per session after the first completed game.
- The ATT prompt is requested after initial launch; declining tracking still allows full access to all game modes.
```

### 국문 요약 (참고용)
- 별도 회원가입 불필요 (클래식·연습 모드는 오프라인 즉시 플레이 가능, 랭크 모드 및 글로벌 리더보드만 Apple Game Center 사용).
- 원작 17x10 보드 비율을 위해 iPhone/iPad 모두 가로모드 전용으로 설계.
- 배너 광고는 홈 화면과 게임 종료 점수판에만 표시되며 게임 중 미노출, 전면 광고는 세션당 첫 판 종료 시 1회만 노출. ATT 거부 시에도 모든 기능 정상 이용 가능.

---

## 6. 최종 업로드 전 체크리스트

1. **실제 AdMob ID 연동 완료** (`Debug/Profile`은 Google 테스트 ID 자동 사용, `Release/Archive`는 실제 ID 자동 적용):
   - iOS 앱 ID: `ca-app-pub-7270548473875604~3036948527` ([ios/Runner/Info.plist](file:///Users/kkbeom/Documents/Apple/ios/Runner/Info.plist))
   - 메인 상단 배너: `ca-app-pub-7270548473875604/7530280199` ([ad_constants.dart](file:///Users/kkbeom/Documents/Apple/lib/core/constants/ad_constants.dart))
   - 게임 완료 전면: `ca-app-pub-7270548473875604/3455303813` ([ad_constants.dart](file:///Users/kkbeom/Documents/Apple/lib/core/constants/ad_constants.dart))
   - 게임 점수판 배너: `ca-app-pub-7270548473875604/1894810136` ([ad_constants.dart](file:///Users/kkbeom/Documents/Apple/lib/core/constants/ad_constants.dart))
2. **웹페이지 공개 호스팅** (`rlarudqja105@gmail.com` 반영 완료):
   - [support.html](file:///Users/kkbeom/Documents/Apple/support.html) 및 [privacy_policy.html](file:///Users/kkbeom/Documents/Apple/privacy_policy.html)을 GitHub Pages 등에 배포 후 URL 입력
3. **App Store Connect 리더보드 2개 생성**:
   - 클래식: `apple_game_classic_high_score` (정수, 높은 점수 우선)
   - 랭크: `apple_game_ranked_clear_time` (경과 시간 - 1/100초, 높은 점수 우선)
