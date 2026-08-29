# 퐁핑퐁 (pongpingpong)

탁구장 레슨 운영을 하나의 앱으로 통합하는 모바일 서비스.
관장(OWNER) · 강사(COACH) · 수강생(STUDENT)이 함께 쓰는, 레슨 일정 → 출결 → 보강 → 회원 → 정산 흐름 관리 앱이다.

---

## 목차

1. [왜 개발하게 되었나](#1-왜-개발하게-되었나)
2. [핵심 도메인 개념](#2-핵심-도메인-개념)
3. [기술 스택](#3-기술-스택)
4. [아키텍처](#4-아키텍처)
5. [프로젝트 구조](#5-프로젝트-구조)
6. [개발 환경 준비](#6-개발-환경-준비)
7. [실행 방법](#7-실행-방법)
8. [API 요약](#8-api-요약)
9. [브랜치 전략 & 개발 워크플로우](#9-브랜치-전략--개발-워크플로우)
10. [현재까지 진행 상황](#10-현재까지-진행-상황)
11. [앞으로 할 일](#11-앞으로-할-일)

---

## 1. 왜 개발하게 되었나

탁구장 레슨 운영 업무가 전화, 문자, 카카오톡, Excel 등으로 흩어져 있어 아래와 같은 문제가 반복된다.

- **강사**: 수강생의 보강 · 결석 · 일정 변경을 개별 연락으로 일일이 조율해야 한다.
- **관장**: 실제 수업 횟수와 보강 / 휴강 내역을 수기로 확인해서 강사 급여를 Excel로 계산해야 한다.
- **수강생**: 보강이나 일정 변경을 위해 전화 · 문자 · 카톡으로 강사에게 직접 문의해야 한다.

이 앱은 관장이 서비스를 도입하는 두 가지 핵심 이유를 MVP의 축으로 삼는다.

- **축 A (일정 조율)**: 수강생 문의 응대 부담 감소 — 보강/일정 변경을 앱 안에서 셀프 처리.
- **축 B (운영/정산)**: 급여 자동 계산 — 실제 진행된 레슨을 근거로 실시간 누적 계산.

가장 중요한 설계 원칙은 **'예정된 레슨(Recurring)'과 '실제로 수행된 레슨(Actual)'을 분리**하는 것이다. 이 분리가 출결·보강·정산 로직 전체의 신뢰성을 보장한다.

---

## 2. 핵심 도메인 개념

| 개념 | 설명 |
|------|------|
| Recurring Lesson | 정규 레슨 규칙. 레슨플랜(주당횟수 × 레슨시간 × 월요금)으로 요일/시간/강사가 고정 배정된 반복 스케줄 |
| Actual Lesson | 특정 날짜에 실제로 발생/예정된 레슨. Recurring과 반드시 분리 |
| Attendance | 출결 상태 (SCHEDULED / ATTENDED / LATE / ABSENT / NO_SHOW / CANCELLED) |
| Makeup (보강) | 결석분은 소멸되지 않고 다른 시간에 소진하는 **대체(Substitution) 모델**. 보강 제공 여부/월 N회 제한은 탁구장별 설정값 |
| Settlement (정산) | 강사 급여 = 실제 진행된 레슨 횟수 × 레슨단가 × 탁구장 정산율. 결석 제외, 보강 포함, 실시간 누적 |

**보강 예약 — 낙관적 검증**: 슬롯 *선택* 과 *확정* 을 분리한다. 확정 시점에 서버에서 재검증하여, 동일 슬롯을 두 명이 동시에 예약해도 **한 명만 성공**(DB 행 잠금)하고 나머지는 "다른 시간 안내"로 유도한다.

> 상세 규칙은 [`.kiro/steering/business-rules.md`](.kiro/steering/business-rules.md), 유저 플로우는 [`.kiro/steering/user-flows.md`](.kiro/steering/user-flows.md) 참조.

---

## 3. 기술 스택

| 영역 | 선택 | 비고 |
|------|------|------|
| Frontend | Flutter (Dart) | Android 우선, iOS 확장 |
| 상태관리 | Riverpod | Provider / FutureProvider |
| 라우팅 | go_router | 역할별 ShellRoute 분리 |
| Backend | Python FastAPI | async, Pydantic 검증 |
| ORM / 마이그레이션 | SQLAlchemy 2.0 / Alembic | |
| Database | **MariaDB (Docker)** | ADR-007로 PostgreSQL에서 변경 |
| DB 드라이버 | PyMySQL | |
| 인증 | 카카오 OAuth 2.0 + 자체 JWT | Access / Refresh Token |
| 로컬 저장소 | flutter_secure_storage | JWT 보관 |

> DB를 MariaDB로 바꾼 배경은 [`docs/adr/007-database-mariadb.md`](docs/adr/007-database-mariadb.md), 전체 기술 근거는 [`docs/architecture.md`](docs/architecture.md) 참조.

---

## 4. 아키텍처

```
┌──────────────┐      ┌──────────────────┐      ┌────────────────┐
│  Flutter App │ ───▶ │  FastAPI (local) │ ───▶ │  MariaDB       │
│ (Android/iOS)│      │  uvicorn :8000   │      │ (Docker :3309) │
└──────────────┘      └──────────────────┘      └────────────────┘
       │                       │
       ▼                       ▼
  flutter_secure_storage   카카오 OAuth 서버
      (JWT 저장)            (access token 검증)
```

- **Feature-first + Layer 분리**: UI(presentation)와 비즈니스/데이터 계층 분리, 과도한 Clean Architecture 지양.
- **역할별 분리**: OWNER / COACH / STUDENT 영역을 독립 feature로 유지 (나중에 앱 분리 용이).
- **보강 동시성**: MariaDB InnoDB 행 잠금(`SELECT ... FOR UPDATE`)으로 슬롯 선점 보장.

---

## 5. 프로젝트 구조

```
pingpong/
├── docker-compose.yml        # MariaDB(Docker) — DB만 컨테이너
├── docs/
│   ├── architecture.md       # 아키텍처 & 기술 결정
│   ├── adr/                  # Architecture Decision Records
│   └── figma/                # Figma 디자인 덤프 분석
├── backend/                  # FastAPI
│   ├── app/
│   │   ├── core/             # config, database(engine/session), security(JWT)
│   │   ├── auth/             # 카카오 로그인, JWT, get_current_user
│   │   ├── clubs/            # 탐색(탁구장 목록/상세)
│   │   ├── student/          # 수강생 홈, 마이페이지
│   │   ├── makeup/           # 보강 슬롯 조회/확정
│   │   ├── invites/          # 초대 조회/수락
│   │   ├── models.py         # SQLAlchemy 모델
│   │   └── seed.py           # 시드 데이터
│   ├── alembic/              # 마이그레이션
│   └── requirements.txt
└── frontend/                 # Flutter
    └── lib/
        ├── app/              # 진입점, 라우터, 테마(디자인 토큰)
        ├── features/
        │   ├── auth/         # 로그인, 초대 수락
        │   └── student/      # 탐색/홈/보강/마이페이지 + 하단탭 셸
        └── shared/           # 모델, DTO, API 클라이언트/리포지토리, 공통 위젯
```

---

## 6. 개발 환경 준비

### 필수 도구

| 도구 | 버전(개발 기준) |
|------|------|
| Flutter | 3.44.x (stable) |
| Dart | Flutter 포함 |
| Python | 3.10.x |
| Docker Desktop | 24.x 이상 |

### 최초 세팅

```bash
# 1) 저장소 클론
git clone https://github.com/ryudain05/pongpingpong.git
cd pongpingpong

# 2) 환경변수 파일 준비 (.env 는 git에 포함되지 않음)
#    - 루트 .env : docker-compose(MariaDB)용
#    - backend/.env : 백엔드 앱용 (카카오 키, JWT, DB 접속정보)
```

루트 `.env` 예시:

```env
DB_NAME=pingpong
DB_USER=pingpong
DB_PASSWORD=pingpong
DB_ROOT_PASSWORD=root
DB_PORT=3309
```

`backend/.env` 예시:

```env
KAKAO_REST_API_KEY=<카카오 REST API 키>
JWT_SECRET_KEY=<임의의 시크릿>
JWT_ALGORITHM=HS256
ACCESS_TOKEN_EXPIRE_MINUTES=30
REFRESH_TOKEN_EXPIRE_DAYS=7

DB_HOST=127.0.0.1
DB_PORT=3309
DB_NAME=pingpong
DB_USER=pingpong
DB_PASSWORD=pingpong
```

> 호스트 포트가 `3309`인 이유: 로컬에 이미 다른 MariaDB(3306~3308)가 떠 있어 충돌을 피했다. 사용 중인 포트가 없다면 3306으로 바꿔도 된다.

---

## 7. 실행 방법

### 7-1. 데이터베이스 (Docker)

```bash
# 프로젝트 루트에서 — MariaDB 컨테이너 기동
docker compose up -d

# 상태 확인 (healthy 여야 함)
docker compose ps
```

### 7-2. 백엔드 (FastAPI)

```bash
cd backend

# 가상환경 활성화 (최초 1회 의존성 설치: pip install -r requirements.txt)
source venv/bin/activate

# DB 스키마 마이그레이션 적용
PYTHONPATH=. alembic upgrade head

# 시드 데이터 주입 (최초 1회, 멱등)
PYTHONPATH=. python -m app.seed

# 서버 실행
PYTHONPATH=. uvicorn app.main:app --host 127.0.0.1 --port 8000 --reload
```

- API 문서(Swagger): http://127.0.0.1:8000/docs
- 헬스 체크: http://127.0.0.1:8000/health

### 7-3. 프론트엔드 (Flutter)

```bash
cd frontend
flutter pub get

# 에뮬레이터/기기 연결 후 실행
flutter run
```

- Android 에뮬레이터는 백엔드를 `http://10.0.2.2:8000` 으로, iOS 시뮬레이터/기기는 `http://localhost:8000` 으로 접근한다 (`lib/shared/constants/api_constants.dart`에서 자동 분기).

### 7-4. 검증

```bash
# 프론트
cd frontend && flutter analyze && flutter test

# 시드 계정 기반 API 확인 예 (백엔드/DB가 떠 있을 때)
curl http://127.0.0.1:8000/api/clubs
```

---

## 8. API 요약

| Method | Endpoint | 인증 | 설명 |
|--------|----------|------|------|
| POST | `/api/auth/kakao` | - | 카카오 토큰 검증 → User upsert → JWT 발급 |
| POST | `/api/auth/refresh` | - | refresh 토큰으로 access 토큰 재발급 |
| GET | `/api/auth/me` | ✅ | 현재 사용자 정보 |
| GET | `/api/clubs` | - | 탐색: 탁구장 목록 |
| GET | `/api/clubs/{id}` | - | 탁구장 상세(강사/레슨플랜 포함) |
| GET | `/api/student/home` | ✅ | 홈: 다음 레슨, 이번주 일정, 보강 잔여 |
| GET | `/api/student/mypage` | ✅ | 마이페이지: 내 정보 + 연동 탁구장 |
| GET | `/api/makeup/slots` | ✅ | 보강 후보 슬롯 (마감 슬롯 포함) |
| POST | `/api/makeup/confirm` | ✅ | 보강 확정(낙관적 검증). 선점 시 409, 잔여 없음 400 |
| GET | `/api/invites/{code}` | - | 초대장 정보 확인 |
| POST | `/api/invites/{code}/accept` | ✅ | 초대 수락 → 탁구장 연동(Enrollment) |

> 시드 초대 코드: `WELCOME2026`

---

## 9. 브랜치 전략 & 개발 워크플로우

브랜치별 기록을 보존하기 위해 **머지 후에도 브랜치를 삭제하지 않는다.**

```
main        ← 기본 브랜치. 안정 기준점, 직접 작업하지 않음
 └─ dev     ← 통합 개발 브랜치. feature 완성 시 여기로 머지
     ├─ beta   ← 릴리스 후보 (dev 기준 승격)
     └─ alpha  ← 초기 릴리스 라인
feature/*   ← 큰 task 단위 작업 브랜치 (dev에서 분기 → dev로 --no-ff 머지)
```

**규칙**

1. 새 기능/큰 task는 `dev`에서 `feature/<이름>` 브랜치를 만들어 작업한다.
2. 기능이 완성되면 `dev`로 `--no-ff` 머지한다 (머지 커밋으로 이력 명확화).
3. 머지된 feature 브랜치는 **삭제하지 않는다** (브랜치별 기록 보존).
4. `main`은 직접 건드리지 않는다.
5. 배포 단계에서 `dev` → `beta`/`alpha`로 승격한다.

**커밋 컨벤션**: `feat / fix / chore / docs / refactor(범위): 설명`

---

## 10. 현재까지 진행 상황

MVP는 Figma 디자인이 완성된 **수강생 + 공통(로그인/초대)** 영역을 우선 구현했다.

- ✅ Figma 디자인 시스템 반영 (색상/타이포/스페이싱 토큰, 테마, 공통 위젯)
- ✅ 수강생/공통 화면: 로그인, 초대 수락, 탐색홈, 탁구장 상세, 홈(레슨일정), 보강요청(선택/실패/완료), 마이페이지
- ✅ MariaDB(Docker) + SQLAlchemy + Alembic + 시드 데이터
- ✅ 백엔드 API: 인증(DB 영속화), 탐색, 홈, 보강(낙관적 검증/동시성), 초대
- ✅ 프론트 ↔ 백엔드 실제 API 연동 (mock 제거, 로딩/에러 상태 처리)

검증: `flutter analyze` 0 이슈, `flutter test` 통과, 백엔드 전 엔드포인트 정상 응답 및 보강 동시성(409) 확인.

---

## 11. 앞으로 할 일

- 강사(COACH) 영역: 캘린더, 출결, 보강요청함, 담당 수강생, 급여조회 (Figma 확정 후)
- 관장(OWNER) 영역: 대시보드, 전체 강사 스케줄/슬롯 배정, 회원/강사 관리, 급여 계산, 운영 설정
- 알림(FCM) 연동
- **CI/CD (GitHub Actions)**: 백엔드 Docker 이미지화 + push 시 자동 빌드/재배포 (ADR-007에 따라 이 단계에서 백엔드 컨테이너화 진행 예정)
