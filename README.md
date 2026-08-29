# 퐁핑퐁 (pongpingpong)

탁구장 레슨 운영을 하나의 앱으로 통합하는 모바일 서비스입니다.
관장 · 강사 · 수강생이 함께 사용하며, **레슨 일정 → 출결 → 보강 → 회원 → 정산**의 흐름을 앱 안에서 관리합니다.

전화 · 문자 · 카카오톡 · Excel로 흩어져 있던 레슨 운영 업무를 한곳으로 모아, 수강생은 보강을 직접 신청하고 관장은 강사 급여를 자동으로 집계할 수 있습니다.

---

## 목차

1. [서비스 개요](#1-서비스-개요)
2. [사용자별 기능 안내](#2-사용자별-기능-안내)
3. [사용 방법 (수강생)](#3-사용-방법-수강생)
4. [핵심 개념 안내](#4-핵심-개념-안내)
5. [기술 스택](#5-기술-스택)
6. [시스템 구성](#6-시스템-구성)
7. [프로젝트 구조](#7-프로젝트-구조)
8. [설치 및 실행 안내](#8-설치-및-실행-안내)
9. [API 레퍼런스](#9-api-레퍼런스)
10. [브랜치 전략 & 기여 워크플로우](#10-브랜치-전략--기여-워크플로우)
11. [구현 현황](#11-구현-현황)
12. [로드맵](#12-로드맵)

---

## 1. 서비스 개요

퐁핑퐁은 탁구장 레슨 운영을 디지털화한 모바일 앱입니다. 다음 두 가지를 핵심 가치로 제공합니다.

- **일정 조율 자동화**: 수강생이 결석 시 보강을 앱에서 직접 신청하고, 강사는 확정 알림만 받습니다. 개별 연락으로 조율하던 부담이 사라집니다.
- **운영/정산 자동화**: 실제 진행된 레슨을 기준으로 강사 급여가 실시간 누적 집계됩니다. 수기 Excel 계산이 필요 없습니다.

앱은 누구나 설치해 탁구장을 **탐색**할 수 있으며, 실제 수강 등록은 관장/강사가 보낸 **초대장**으로 연동합니다.

---

## 2. 사용자별 기능 안내

| 역할 | 주요 기능 |
|------|-----------|
| 수강생 (STUDENT) | 탁구장 탐색, 초대 수락으로 연동, 레슨 일정 확인, 보강 신청, 마이페이지 |
| 강사 (COACH) | 레슨 캘린더, 출결 관리, 보강 요청 조율, 담당 수강생 조회, 급여 조회 *(예정)* |
| 관장 (OWNER) | 대시보드, 전체 강사 스케줄/슬롯 배정, 회원·강사 관리, 급여 계산, 운영 설정 *(예정)* |

> 현재 릴리스에는 **수강생 + 공통(로그인/초대)** 기능이 제공됩니다. 강사·관장 기능은 로드맵에 따라 추가될 예정입니다.

---

## 3. 사용 방법 (수강생)

1. **로그인**: 앱을 실행하고 "카카오로 시작하기"로 로그인합니다.
2. **탁구장 탐색**: 하단 탭의 탐색 화면에서 지역·이름으로 탁구장을 찾고, 카드를 눌러 상세(소개·강사·레슨플랜)를 확인합니다.
3. **초대 수락**: 관장/강사가 보낸 초대 링크로 들어와 수강권 정보(레슨플랜·담당 강사·시작일)를 확인하고 "초대 수락하기"를 누르면 탁구장과 연동됩니다.
4. **레슨 일정 확인**: 연동 후 홈 화면에서 다음 레슨, 이번 주 일정, 이번 달 보강 잔여 횟수를 확인합니다.
5. **보강 신청**:
   - "보강 요청"에서 강사의 가능 시간을 확인합니다.
   - 원하는 시간을 선택하고 "확정하기"를 누릅니다.
   - 확정되면 완료 화면이 표시되고 강사에게 알림이 전송됩니다.
   - 만약 다른 수강생이 먼저 같은 시간을 선점했다면 "이미 선점된 시간" 안내가 표시되며, 다른 시간을 다시 선택하면 됩니다.
6. **마이페이지**: 내 정보와 연동된 탁구장 목록을 확인합니다.

---

## 4. 핵심 개념 안내

| 개념 | 설명 |
|------|------|
| Recurring Lesson | 정규 레슨 규칙. 레슨플랜(주당횟수 × 레슨시간 × 월요금)으로 요일/시간/강사가 고정 배정된 반복 스케줄 |
| Actual Lesson | 특정 날짜에 실제로 발생/예정된 레슨. 정규 규칙과 분리해 관리 |
| Attendance | 출결 상태 (SCHEDULED / ATTENDED / LATE / ABSENT / NO_SHOW / CANCELLED) |
| Makeup (보강) | 결석분을 다른 시간에 소진하는 대체 모델. 제공 여부·월 N회 제한은 탁구장별 설정값 |
| Settlement (정산) | 강사 급여 = 실제 진행 레슨 수 × 레슨단가 × 탁구장 정산율. 결석 제외, 보강 포함, 실시간 누적 |

**보강 신청의 동시성 처리**: 슬롯 *선택* 과 *확정* 을 분리합니다. 확정 시 서버가 재검증하여, 동일 슬롯을 두 명이 동시에 신청해도 한 명만 성공(DB 행 잠금)하고 나머지는 다른 시간을 안내받습니다.

> 상세 규칙: [`.kiro/steering/business-rules.md`](.kiro/steering/business-rules.md) · 유저 플로우: [`.kiro/steering/user-flows.md`](.kiro/steering/user-flows.md)

---

## 5. 기술 스택

| 영역 | 선택 | 비고 |
|------|------|------|
| Frontend | Flutter (Dart) | Android 우선, iOS 확장 |
| 상태관리 | Riverpod | Provider / FutureProvider |
| 라우팅 | go_router | 역할별 ShellRoute 분리 |
| Backend | Python FastAPI | async, Pydantic 검증 |
| ORM / 마이그레이션 | SQLAlchemy 2.0 / Alembic | |
| Database | MariaDB (Docker) | ADR-007로 PostgreSQL에서 변경 |
| DB 드라이버 | PyMySQL | |
| 인증 | 카카오 OAuth 2.0 + 자체 JWT | Access / Refresh Token |
| 로컬 저장소 | flutter_secure_storage | JWT 보관 |

> DB 변경 배경: [`docs/adr/007-database-mariadb.md`](docs/adr/007-database-mariadb.md) · 전체 기술 근거: [`docs/architecture.md`](docs/architecture.md)

---

## 6. 시스템 구성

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

- **Feature-first + Layer 분리**: UI(presentation)와 비즈니스/데이터 계층 분리.
- **역할별 분리**: 수강생 / 강사 / 관장 영역을 독립 feature로 유지.
- **보강 동시성**: MariaDB InnoDB 행 잠금(`SELECT ... FOR UPDATE`)으로 슬롯 선점 보장.

---

## 7. 프로젝트 구조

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

## 8. 설치 및 실행 안내

### 8-1. 필수 도구

| 도구 | 버전(개발 기준) |
|------|------|
| Flutter | 3.44.x (stable) |
| Dart | Flutter 포함 |
| Python | 3.10.x |
| Docker Desktop | 24.x 이상 |

### 8-2. 최초 세팅

```bash
git clone https://github.com/ryudain05/pongpingpong.git
cd pongpingpong
```

환경변수 파일을 준비합니다 (`.env`는 git에 포함되지 않습니다).

루트 `.env` (docker-compose용):

```env
DB_NAME=pingpong
DB_USER=pingpong
DB_PASSWORD=pingpong
DB_ROOT_PASSWORD=root
DB_PORT=3309
```

`backend/.env` (백엔드 앱용):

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

> 호스트 포트 `3309`는 로컬에 이미 다른 MariaDB가 떠 있는 경우를 피하기 위한 값입니다. 사용 중인 포트가 없다면 3306으로 바꿔도 됩니다.

### 8-3. 데이터베이스 실행 (Docker)

```bash
docker compose up -d      # MariaDB 컨테이너 기동
docker compose ps         # 상태 확인 (healthy 여야 함)
```

### 8-4. 백엔드 실행 (FastAPI)

```bash
cd backend
source venv/bin/activate                       # 최초 1회: pip install -r requirements.txt

PYTHONPATH=. alembic upgrade head              # DB 스키마 마이그레이션
PYTHONPATH=. python -m app.seed                # 시드 데이터 주입 (최초 1회, 멱등)
PYTHONPATH=. uvicorn app.main:app --host 127.0.0.1 --port 8000 --reload
```

- API 문서(Swagger): http://127.0.0.1:8000/docs
- 헬스 체크: http://127.0.0.1:8000/health

### 8-5. 프론트엔드 실행 (Flutter)

```bash
cd frontend
flutter pub get
flutter run                                    # 에뮬레이터/기기 연결 후
```

- Android 에뮬레이터는 백엔드를 `http://10.0.2.2:8000`, iOS 시뮬레이터/기기는 `http://localhost:8000`으로 접근합니다 (`lib/shared/constants/api_constants.dart`에서 자동 분기).

### 8-6. 검증

```bash
cd frontend && flutter analyze && flutter test
curl http://127.0.0.1:8000/api/clubs           # 백엔드/DB 기동 후
```

---

## 9. API 레퍼런스

| Method | Endpoint | 인증 | 설명 |
|--------|----------|------|------|
| POST | `/api/auth/kakao` | - | 카카오 토큰 검증 → 사용자 upsert → JWT 발급 |
| POST | `/api/auth/refresh` | - | refresh 토큰으로 access 토큰 재발급 |
| GET | `/api/auth/me` | ✅ | 현재 사용자 정보 |
| GET | `/api/clubs` | - | 탐색: 탁구장 목록 |
| GET | `/api/clubs/{id}` | - | 탁구장 상세(강사/레슨플랜 포함) |
| GET | `/api/student/home` | ✅ | 홈: 다음 레슨, 이번 주 일정, 보강 잔여 |
| GET | `/api/student/mypage` | ✅ | 마이페이지: 내 정보 + 연동 탁구장 |
| GET | `/api/makeup/slots` | ✅ | 보강 후보 슬롯 (마감 슬롯 포함) |
| POST | `/api/makeup/confirm` | ✅ | 보강 확정. 선점 시 409, 잔여 없음 400 |
| GET | `/api/invites/{code}` | - | 초대장 정보 확인 |
| POST | `/api/invites/{code}/accept` | ✅ | 초대 수락 → 탁구장 연동 |

> 시드 초대 코드: `WELCOME2026`

---

## 10. 브랜치 전략 & 기여 워크플로우

브랜치별 기록을 보존하기 위해 **머지 후에도 feature 브랜치를 삭제하지 않습니다.**

```
main            ← 기본 브랜치. 안정 기준점
 └─ dev-release ← 통합 개발 브랜치. feature 완성 시 여기로 머지
     ├─ beta-release   ← 릴리스 후보 (dev-release 기준 승격)
     └─ alpha-release  ← 초기 릴리스 라인
feature/*       ← 큰 task 단위 작업 브랜치 (dev-release에서 분기 → --no-ff 머지)
```

**규칙**

1. 새 기능/큰 task는 `dev-release`에서 `feature/<이름>` 브랜치를 만들어 작업합니다.
2. 기능이 완성되면 `dev-release`로 `--no-ff` 머지합니다.
3. 머지된 feature 브랜치는 삭제하지 않습니다 (기록 보존).
4. 배포 단계에서 `dev-release` → `beta-release` / `alpha-release`로 승격합니다.

**커밋 컨벤션**: `feat / fix / chore / docs / refactor(범위): 설명`

---

## 11. 구현 현황

현재 릴리스는 Figma 디자인이 완성된 **수강생 + 공통(로그인/초대)** 영역을 제공합니다.

- ✅ Figma 디자인 시스템 반영 (색상/타이포/스페이싱 토큰, 테마, 공통 위젯)
- ✅ 수강생/공통 화면: 로그인, 초대 수락, 탐색홈, 탁구장 상세, 홈(레슨일정), 보강요청(선택/실패/완료), 마이페이지
- ✅ MariaDB(Docker) + SQLAlchemy + Alembic + 시드 데이터
- ✅ 백엔드 API: 인증(DB 영속화), 탐색, 홈, 보강(동시성 처리), 초대
- ✅ 프론트 ↔ 백엔드 실제 API 연동 (로딩/에러 상태 처리)

검증 기준: `flutter analyze` 0 이슈, `flutter test` 통과, 백엔드 전 엔드포인트 정상 응답 및 보강 동시성(409) 확인.

---

## 12. 로드맵

- 강사(COACH) 영역: 캘린더, 출결, 보강요청함, 담당 수강생, 급여조회
- 관장(OWNER) 영역: 대시보드, 전체 강사 스케줄/슬롯 배정, 회원/강사 관리, 급여 계산, 운영 설정
- 알림(FCM) 연동
- CI/CD (GitHub Actions): 백엔드 Docker 이미지화 + push 시 자동 빌드/재배포
