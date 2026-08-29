# Architecture — PingPong

## 프로젝트 개요

탁구장 레슨 운영 관리 모바일 앱 (PingPong)

- 플랫폼: Android 우선, iOS 확장
- 개발: 1인 개발
- 목표 기간: 1~6개월 내 MVP 완료

---

## 1. 앱 분리 전략

### 결정: 하나의 앱으로 시작

개발 1인/소규모 기준에서 앱을 나누면 앱스토어 심사·배포·버전관리 고정비가 2배로 늘어남.
현재 IA상 강사/관장님 영역과 수강생 영역이 메뉴 단위로 거의 겹치지 않아,
트래픽이 늘고 니즈가 명확히 갈릴 때 코드 재작업 거의 없이 두 앱으로 분리 가능.

### 분리 대비 설계 원칙

1. 로그인 후 역할별로 완전히 다른 홈화면/네비게이션으로 분기
   (강사·관장님용 탭바 vs 수강생용 탭바를 아예 다르게)
2. 수강생용 화면(탐색 등)에만 앱스토어 마케팅/최적화 신경쓰기
   (강사·관장님은 초대장으로 진입하므로 스토어 검색 유입 고려 불필요)

---

## 2. 정보구조 (IA)

### 0. 공개 영역 (비로그인)

- 탁구장/강사 탐색
- 회원가입 / 로그인

### 1. 수강생 영역

- (연동 전) 탁구장 연동하기 — 초대장 링크로 진입
- (연동 후) 레슨일정 (캘린더)
- (연동 후) 보강잔여횟수 확인 / 보강요청
- 마이페이지 (내 정보, 연동된 탁구장 리스트)

### 2. 강사 영역

- 오늘의 레슨 (당일 캘린더)
- 전체 레슨 캘린더 (본인 담당만)
- 출결관리
- 보강요청함 (자동승인 확정건 / 취소)
- 가능시간 설정 (보강 후보용)
- 담당 수강생 목록 (상세정보 조회)
- 급여조회 (내 급여, 실시간 누적치)

### 3. 관장님 영역

- 대시보드 (강사별 운영현황 요약)
- 전체 강사 스케줄 (그리드뷰 — 슬롯배정용)
- 신규문의 관리 (가입용 초대장 발송)
- 강사관리 (강사 목록 조회 + 강사초대장 발송)
- 회원관리 (전체 수강생)
- 강사별 수업내역 집계
- 급여계산 (강사별 실시간 누적치 + 상세내역)
- 탁구장 설정
    - 프로필 (탐색화면 노출용 — 사진/소개글, 선택)
    - 운영설정 (레슨플랜 / 보강정책 / 당일취소정책 / 정산율, 필수)

### 4. 공통

- 알림센터

### IA 구조 원칙

- **연동 전(공개) 영역**: 회원가입, 탁구장/강사 탐색
- **연동 후(비공개) 영역**: 캘린더, 보강요청, 출결, 급여, 회원관리, 탁구장 설정
- 관장님 온보딩은 2단계: **필수(운영설정)** → 없으면 기능 자체가 안 돌아감 / **선택(탐색용 프로필)** → 안 채워도 서비스 운영엔 지장 없음
- 관장님 운영설정(필수)을 다 채우지 않으면 전체강사스케줄/급여계산 등 다른 메뉴가 잠기는 구조 (온보딩 완료여부에 따른 잠금 로직 필요)

---

## 3. 하단 네비게이션 구성

### 강사 (4탭)

| 탭 | 포함 내용 |
|------|------|
| 캘린더 | 오늘의 레슨 + 전체 레슨 캘린더 (일/주/월 토글). 레슨 탭하면 출결체크로 진입 |
| 보강요청함 | 자동승인 확정건 / 취소 |
| 담당수강생 | 목록 + 상세정보 |
| 더보기 | 가능시간설정, 급여조회, 마이페이지 |

### 관장님 (5탭)

| 탭 | 포함 내용 |
|------|------|
| 대시보드 | 강사별 운영현황 요약 (홈) |
| 스케줄 | 전체강사스케줄(그리드뷰) + 슬롯배정. 신규문의(초대장발송)는 이 탭 안 + 버튼 |
| 구성원 | 회원관리 + 강사관리 서브탭 |
| 급여 | 급여계산 + 강사별 수업내역집계(하위화면) |
| 더보기 | 탁구장설정 (프로필/운영설정) |

### 수강생 — 연동 상태에 따라 탭 구성이 바뀜

| 상태 | 탭 구성 |
|------|------|
| 연동 전 (초대 안받음) | 탐색(홈) / 마이페이지 — 2개 |
| 연동 후 | 홈(레슨일정) / 보강요청 / 마이페이지 — 3개, "탐색" 탭이 "홈"으로 교체됨 |

> 원칙: 연동 여부에 따라 탭 자체가 바뀌는 구조는, 관장님 운영설정 완료 여부에 따라 메뉴가 잠기는 구조와 동일한 패턴 (상태 기반 잠금/해제)

---

## 4. 기술 스택

| 항목 | 선택 | 비고 |
|------|------|------|
| Frontend | Flutter (Dart) | Android/iOS 크로스 플랫폼 |
| Architecture | Feature-first + Layer 분리 | 과도한 Clean Architecture 지양 |
| State Management | Riverpod (code-gen) | @riverpod annotation 사용 |
| Router | go_router | Flutter 팀 공식 유지보수 |
| Backend | Python FastAPI | async 기반, GCP Cloud Run 배포 |
| Database | MariaDB (Docker) | 동시성 제어, ACID 보장 (ADR-007로 PostgreSQL에서 변경) |
| Authentication | OAuth 2.0 (카카오) + JWT | 자체 JWT 발급 |
| Push Notification | Firebase Cloud Messaging (FCM) | GCP 네이티브 |
| Calendar Package | Syncfusion Flutter Calendar | 월간/주간/타임라인 뷰 |
| Local Storage | shared_preferences + flutter_secure_storage | 서버 중심, 오프라인 DB 불필요 |
| Testing | Unit + Widget + Integration 단계별 | 핵심 비즈니스 룰 우선 |

## 상세 결정 근거

### 4.1 Flutter Architecture — Feature-first + Layer 분리

- Feature별로 `presentation / application / data` 레이어만 분리
- 공통 코드는 `shared/` 영역으로 관리
- Feature 간 직접 의존 최소화
- Repository abstraction 사용으로 테스트 가능한 구조 유지

### 4.2 State Management — Riverpod (code-gen)

- 2026년 기준 새 Flutter 앱의 사실상 표준
- `@riverpod` annotation으로 보일러플레이트 최소화
- Repository 패턴과 자연스럽게 연동
- 테스트 시 Provider override로 Mock 주입 용이

### 4.3 Router — go_router

- Flutter 팀 공식 관리 → 장기 유지보수 안정
- Riverpod과의 redirect 연동 패턴 성숙
- 딥링크, 인증 가드 지원
- URL 기반 선언적 라우팅으로 직관적
- **역할별 ShellRoute 분기 구현에 적합** (강사/관장님/수강생 각각 다른 탭바)

### 4.4 Backend — FastAPI (Python)

- Python 숙련으로 학습 비용 0
- async/await 기반 비동기 처리 우수
- SQLAlchemy 2.0 + PyMySQL로 MariaDB 연동
- Pydantic으로 request/response 검증 자동화
- Swagger UI 자동 생성
- Docker + GCP Cloud Run 배포 간단

### 4.5 Database — MariaDB (Docker) *(ADR-007: PostgreSQL에서 변경)*

- 보강 동시성 제어: InnoDB 행 잠금(`SELECT ... FOR UPDATE`) + UNIQUE 제약으로 슬롯 선점 보장
- `JSON` 타입으로 유연한 정책 저장 (탁구장마다 다른 보강정책)
- Recurring Rule 저장에 적합
- ACID 보장으로 정산 데이터 신뢰성 확보
- Docker로 로컬 환경 통일 (현재는 DB만 컨테이너, 백엔드는 로컬 실행)
- ORM: SQLAlchemy 2.0 + PyMySQL, 마이그레이션: Alembic
- **백엔드 컨테이너화는 추후 CI/CD(GitHub Actions)에서 진행 예정** (자동 빌드/재배포)

### 4.6 Authentication — OAuth 2.0 + JWT

- `kakao_flutter_sdk`로 카카오 로그인
- FastAPI 백엔드에서 자체 JWT 발급/검증
- 역할(OWNER/COACH/STUDENT)은 JWT claims에 포함
- `flutter_secure_storage`로 토큰 안전 저장
- Access Token + Refresh Token 방식

### 4.7 Push Notification — Firebase Cloud Messaging (FCM)

- GCP 네이티브, 별도 비용 없음
- 보강 확정/취소, 일정 변경, 리마인드 알림에 사용
- Topic 기반으로 역할별 알림 가능
- 서버(FastAPI)에서 FCM Admin SDK로 발송

### 4.8 Calendar Package — Syncfusion Flutter Calendar

- 월간/주간/일간/타임라인 뷰 내장
- 강사별 리소스 캘린더 지원 (Resource View) → 관장님 그리드뷰에 적합
- 커뮤니티 라이선스(개인/소규모) 무료
- 드래그 앤 드롭, 반복 이벤트 지원

### 4.9 Local Storage

- 서버 중심 (오프라인 모드 불필요)
- 설정값/캐시: `shared_preferences`
- 토큰/민감 정보: `flutter_secure_storage`
- 추후 오프라인 지원 필요 시 Drift 검토

### 4.10 Testing Strategy

**Flutter:**
- Unit Test: 핵심 비즈니스 로직 (보강 정책 검증, 정산 계산, 출결 상태 전이)
- Widget Test: 주요 UI 컴포넌트
- Integration Test: 인증 플로우, 보강 예약 플로우
- Riverpod의 `ProviderContainer` override로 Mock 주입

**FastAPI:**
- pytest + httpx로 API 테스트
- 핵심 비즈니스 로직 단위 테스트
- DB 관련 테스트는 테스트용 PostgreSQL 컨테이너 사용

---

## 5. 인프라 구성

```
┌─────────────┐     ┌──────────────────┐     ┌────────────────┐
│  Flutter App │────▶│  FastAPI (Cloud   │────▶│  PostgreSQL    │
│  (Android/  │     │  Run / Docker)   │     │  (Docker)      │
│   iOS)      │     └──────────────────┘     └────────────────┘
└─────────────┘              │
       │                     │
       ▼                     ▼
┌─────────────┐     ┌──────────────────┐
│  FCM Push   │     │  카카오 OAuth     │
│  Notification│     │  서버            │
└─────────────┘     └──────────────────┘
```

---

## 6. 라우팅 구조 (go_router)

역할별로 독립된 ShellRoute를 사용하여 탭바를 완전히 분리.

```
/ (redirect → 역할별 홈)
├── /public
│   ├── /explore          — 탁구장/강사 탐색 (비로그인 가능)
│   └── /auth             — 카카오 로그인/가입
│
├── /student              — ShellRoute (수강생 탭바)
│   ├── /home             — 레슨일정 (연동후) or 탐색 (연동전)
│   ├── /makeup           — 보강요청 (연동후만)
│   └── /mypage           — 마이페이지
│
├── /coach                — ShellRoute (강사 탭바)
│   ├── /calendar         — 캘린더
│   ├── /makeup-inbox     — 보강요청함
│   ├── /students         — 담당수강생
│   └── /more             — 더보기 (가능시간, 급여, 마이페이지)
│
└── /owner                — ShellRoute (관장님 탭바)
    ├── /dashboard        — 대시보드
    ├── /schedule         — 스케줄 (그리드뷰 + 슬롯배정 + 초대장)
    ├── /members          — 구성원 (회원 + 강사)
    ├── /salary           — 급여
    └── /more             — 더보기 (탁구장설정)
```

### 라우팅 가드 로직

1. 비로그인 → `/public` 만 접근 가능
2. 로그인 후 역할 확인 → 해당 역할의 ShellRoute로 redirect
3. 관장님: 온보딩(운영설정) 미완료 시 → `/owner/more/settings` 로 강제 이동, 다른 탭 잠금
4. 수강생: 연동 전/후에 따라 탭 구성 동적 전환

---

## 관련 ADR

- [ADR-001: State Management - Riverpod](adr/001-state-management.md)
- [ADR-002: Backend Framework - FastAPI](adr/002-backend-framework.md)
- [ADR-003: Database - PostgreSQL](adr/003-database.md) *(ADR-007로 대체됨)*
- [ADR-004: Authentication - OAuth 2.0 + JWT](adr/004-authentication.md)
- [ADR-005: Calendar Package - Syncfusion](adr/005-calendar-package.md)
- [ADR-006: Router - go_router](adr/006-router.md)
- [ADR-007: Database - MariaDB (PostgreSQL 대체) + 백엔드 컨테이너화 연기](adr/007-database-mariadb.md)
