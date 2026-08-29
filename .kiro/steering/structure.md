# Project Structure

## 원칙

- Feature 중심 구조
- UI와 Business Logic 분리
- Domain Logic은 Widget에 작성하지 않음
- Feature 간 직접 의존 최소화
- 공통 코드는 shared/core 영역으로 관리
- 상태관리: Riverpod으로 통일
- Repository abstraction 사용
- 테스트 가능한 구조 유지
- 불필요하게 복잡한 Clean Architecture를 사용하지 않는다

## Feature 분리 기준

역할(OWNER/COACH/STUDENT)별로 독립적인 Feature 그룹을 유지한다.
하나의 앱이지만 나중에 앱 분리가 쉽도록 역할 간 의존을 최소화한다.

```
lib/
├── app/                    — App 진입점, Router 설정
├── features/
│   ├── auth/              — 카카오 로그인, JWT 관리
│   ├── explore/           — 탁구장/강사 탐색 (공개)
│   ├── onboarding/        — 역할별 온보딩 (관장: 운영설정, 강사: 소속연결)
│   ├── student/           — 수강생 전용
│   │   ├── home/
│   │   ├── makeup/
│   │   └── mypage/
│   ├── coach/             — 강사 전용
│   │   ├── calendar/
│   │   ├── makeup_inbox/
│   │   ├── students/
│   │   └── more/          — 가능시간, 급여, 마이페이지
│   └── owner/             — 관장님 전용
│       ├── dashboard/
│       ├── schedule/
│       ├── members/
│       ├── salary/
│       └── settings/      — 탁구장 프로필, 운영설정
├── shared/
│   ├── models/            — 공유 도메인 모델
│   ├── repositories/      — 공유 Repository
│   ├── widgets/           — 공통 UI 컴포넌트
│   ├── utils/             — 유틸리티
│   └── constants/         — 상수
└── main.dart
```

## Layer 구조 (Feature 내부)

각 Feature는 아래 레이어를 선택적으로 가진다:

```
feature_name/
├── presentation/    — Widget, Page, ViewModel(Riverpod Provider)
├── application/     — UseCase / Service (복잡한 비즈니스 로직이 있을 때만)
└── data/            — Repository, DTO, DataSource
```

## Routing 구조

go_router에서 역할별 ShellRoute를 분리한다.
상세 라우팅 맵은 `docs/architecture.md` 참조.
