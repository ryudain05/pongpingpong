# 퐁핑퐁 (pongpingpong)

탁구장 레슨 운영을 하나의 앱으로 통합하는 모바일 서비스입니다.
관장 · 강사 · 수강생이 함께 사용하며, **레슨 일정 → 출결 → 보강 → 회원 → 정산**의 흐름을 앱 안에서 관리합니다.

전화 · 문자 · 카카오톡 · Excel로 흩어져 있던 레슨 운영 업무를 한곳으로 모아, 수강생은 보강을 직접 신청하고 관장은 강사 급여를 자동으로 집계합니다.

---

## 목차

1. [서비스 소개](#1-서비스-소개)
2. [사용자별 기능](#2-사용자별-기능)
3. [수강생 사용 방법](#3-수강생-사용-방법)
4. [강사 사용 방법](#4-강사-사용-방법)
5. [관장 사용 방법](#5-관장-사용-방법)
6. [핵심 개념](#6-핵심-개념)
7. [기술 스택](#7-기술-스택)
8. [시스템 구성](#8-시스템-구성)
9. [프로젝트 구조](#9-프로젝트-구조)
10. [설치 및 실행](#10-설치-및-실행)
11. [API 레퍼런스](#11-api-레퍼런스)

---

## 1. 서비스 소개

퐁핑퐁은 탁구장 레슨 운영을 디지털화한 모바일 앱입니다.

- **일정 조율 자동화**: 수강생이 결석 시 보강을 앱에서 직접 신청하고, 강사는 확정 알림을 받습니다. 개별 연락으로 조율하던 부담이 사라집니다.
- **운영/정산 자동화**: 실제 진행된 레슨을 기준으로 강사 급여가 실시간 누적 집계됩니다. 수기 계산이 필요 없습니다.

앱은 누구나 설치해 탁구장을 탐색할 수 있으며, 실제 수강 등록은 관장/강사가 보낸 초대장으로 연동합니다.

---

## 2. 사용자별 기능

| 역할 | 주요 기능 |
|------|-----------|
| 수강생 (STUDENT) | 탁구장 탐색, 초대 수락으로 연동, 레슨 일정 확인, 보강 신청, 마이페이지 |
| 강사 (COACH) | 레슨 캘린더, 출결 관리, 보강 요청 조율, 담당 수강생 조회, 급여 조회 |
| 관장 (OWNER) | 대시보드, 전체 강사 스케줄/슬롯 배정, 회원·강사 관리, 급여 계산, 운영 설정 |

---

## 3. 수강생 사용 방법

1. **로그인**: 앱을 실행하고 "카카오로 시작하기"로 로그인합니다.
2. **탁구장 탐색**: 탐색 화면에서 지역·이름으로 탁구장을 찾고, 카드를 눌러 상세(소개·강사·레슨플랜)를 확인합니다.
3. **초대 수락**: 관장/강사가 보낸 초대 링크로 들어와 수강권 정보(레슨플랜·담당 강사·시작일)를 확인하고 "초대 수락하기"를 누르면 탁구장과 연동됩니다.
4. **레슨 일정 확인**: 연동 후 홈 화면에서 다음 레슨, 이번 주 일정, 이번 달 보강 잔여 횟수를 확인합니다.
5. **보강 신청**: "보강 요청"에서 강사의 가능 시간을 선택하고 "확정하기"를 누릅니다. 확정되면 강사에게 알림이 전송됩니다. 다른 수강생이 먼저 같은 시간을 선점한 경우 안내가 표시되며 다른 시간을 다시 선택하면 됩니다.
6. **마이페이지**: 내 정보와 연동된 탁구장 목록을 확인합니다.

---

## 4. 강사 사용 방법

1. **소속 연결**: 관장이 보낸 강사 초대 링크로 카카오 로그인 후 탁구장에 소속됩니다.
2. **가능 시간 등록**: 보강 후보로 노출될 가능 시간을 등록합니다.
3. **레슨 캘린더**: 담당 수강생의 레슨을 일/주/월 단위로 확인합니다.
4. **출결 관리**: 레슨을 선택해 출석/지각/결석/노쇼를 기록합니다. 출석 처리분은 급여에 즉시 반영됩니다.
5. **보강 조율**: 수강생이 확정한 보강이 캘린더에 자동 반영됩니다. 개인 사정이 생기면 확정된 보강을 취소할 수 있으며, 이 경우 수강생의 보강권이 자동 복구되고 알림이 전송됩니다.
6. **급여 조회**: 이번 달 실시간 누적 급여액을 확인합니다.

---

## 5. 관장 사용 방법

1. **가입 및 탁구장 생성**: 카카오 로그인으로 자유 가입하고 탁구장 기본 정보를 등록합니다.
2. **운영 설정**: 레슨플랜 · 보강정책 · 당일취소정책 · 정산율을 설정합니다.
3. **회원 초대**: 신규 문의자에게 가입용 초대장(카톡/SMS 링크)을 발송합니다. 수신자가 로그인 후 초대를 수락하면 회원으로 등록됩니다.
4. **강사 관리**: 강사 초대장을 발송해 강사를 소속시키고 목록을 관리합니다.
5. **스케줄·슬롯 배정**: 전체 강사 스케줄(그리드뷰)을 보고 등록된 회원에게 슬롯을 배정합니다. 배정이 확정되면 캘린더에 반영되고 강사에게 알림이 전송됩니다.
6. **급여 계산**: 강사별 수업 내역 집계와 실시간 누적 급여를 확인합니다.

---

## 6. 핵심 개념

| 개념 | 설명 |
|------|------|
| Recurring Lesson | 정규 레슨 규칙. 레슨플랜(주당횟수 × 레슨시간 × 월요금)으로 요일/시간/강사가 고정 배정된 반복 스케줄 |
| Actual Lesson | 특정 날짜에 실제로 발생/예정된 레슨. 정규 규칙과 분리해 관리 |
| Attendance | 출결 상태 (SCHEDULED / ATTENDED / LATE / ABSENT / NO_SHOW / CANCELLED) |
| Makeup (보강) | 결석분을 다른 시간에 소진하는 대체 모델. 제공 여부·월 N회 제한은 탁구장별 설정값 |
| Settlement (정산) | 강사 급여 = 실제 진행 레슨 수 × 레슨단가 × 탁구장 정산율. 결석 제외, 보강 포함, 실시간 누적 |

**보강 신청의 동시성 처리**: 슬롯 *선택* 과 *확정* 을 분리합니다. 확정 시 서버가 재검증하여, 동일 슬롯을 두 명이 동시에 신청해도 한 명만 성공(DB 행 잠금)하고 나머지는 다른 시간을 안내받습니다.

---

## 7. 기술 스택

| 영역 | 선택 | 비고 |
|------|------|------|
| Frontend | Flutter (Dart) | Android / iOS |
| 상태관리 | Riverpod | Provider / FutureProvider |
| 라우팅 | go_router | 역할별 ShellRoute 분리 |
| Backend | Python FastAPI | async, Pydantic 검증 |
| ORM / 마이그레이션 | SQLAlchemy 2.0 / Alembic | |
| Database | MariaDB (Docker) | |
| DB 드라이버 | PyMySQL | |
| 인증 | 카카오 OAuth 2.0 + 자체 JWT | Access / Refresh Token |
| 로컬 저장소 | flutter_secure_storage | JWT 보관 |

> 기술 결정 근거: [`docs/architecture.md`](docs/architecture.md)

---

## 8. 시스템 구성

```
┌──────────────┐      ┌──────────────────┐      ┌────────────────┐
│  Flutter App │ ───▶ │  FastAPI         │ ───▶ │  MariaDB       │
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

## 9. 프로젝트 구조

```
pingpong/
├── docker-compose.yml        # MariaDB(Docker)
├── docs/
│   ├── architecture.md       # 아키텍처 & 기술 결정
│   ├── adr/                  # Architecture Decision Records
│   └── figma/                # Figma 디자인 분석
├── backend/                  # FastAPI
│   ├── app/
│   │   ├── core/             # config, database, security(JWT)
│   │   ├── auth/             # 카카오 로그인, JWT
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
        ├── features/         # auth, student ...
        └── shared/           # 모델, DTO, API 클라이언트/리포지토리, 공통 위젯
```

---

## 10. 설치 및 실행

### 10-1. 필수 도구

| 도구 | 버전 |
|------|------|
| Flutter | 3.44.x (stable) |
| Python | 3.10.x |
| Docker Desktop | 24.x 이상 |

### 10-2. 최초 세팅

```bash
git clone https://github.com/ryudain05/pongpingpong.git
cd pongpingpong
```

환경변수 파일을 준비합니다 (`.env`는 git에 포함되지 않습니다).

루트 `.env`:

```env
DB_NAME=pingpong
DB_USER=pingpong
DB_PASSWORD=pingpong
DB_ROOT_PASSWORD=root
DB_PORT=3309
```

`backend/.env`:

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

### 10-3. 데이터베이스 (Docker)

```bash
docker compose up -d      # MariaDB 컨테이너 기동
docker compose ps         # 상태 확인 (healthy)
```

### 10-4. 백엔드 (FastAPI)

```bash
cd backend
source venv/bin/activate                       # 최초 1회: pip install -r requirements.txt

PYTHONPATH=. alembic upgrade head              # DB 스키마 마이그레이션
PYTHONPATH=. python -m app.seed                # 시드 데이터 주입 (멱등)
PYTHONPATH=. uvicorn app.main:app --host 127.0.0.1 --port 8000 --reload
```

- API 문서(Swagger): http://127.0.0.1:8000/docs
- 헬스 체크: http://127.0.0.1:8000/health

### 10-5. 프론트엔드 (Flutter)

```bash
cd frontend
flutter pub get
flutter run
```

- Android 에뮬레이터는 백엔드를 `http://10.0.2.2:8000`, iOS 시뮬레이터/기기는 `http://localhost:8000`으로 접근합니다.

---

## 11. API 레퍼런스

| Method | Endpoint | 인증 | 설명 |
|--------|----------|------|------|
| POST | `/api/auth/kakao` | - | 카카오 토큰 검증 → 사용자 upsert → JWT 발급 |
| POST | `/api/auth/refresh` | - | refresh 토큰으로 access 토큰 재발급 |
| GET | `/api/auth/me` | ✅ | 현재 사용자 정보 |
| GET | `/api/clubs` | - | 탐색: 탁구장 목록 |
| GET | `/api/clubs/{id}` | - | 탁구장 상세(강사/레슨플랜 포함) |
| GET | `/api/student/home` | ✅ | 홈: 다음 레슨, 이번 주 일정, 보강 잔여 |
| GET | `/api/student/mypage` | ✅ | 마이페이지: 내 정보 + 연동 탁구장 |
| GET | `/api/makeup/slots` | ✅ | 보강 후보 슬롯 |
| POST | `/api/makeup/confirm` | ✅ | 보강 확정. 선점 시 409, 잔여 없음 400 |
| GET | `/api/invites/{code}` | - | 초대장 정보 확인 |
| POST | `/api/invites/{code}/accept` | ✅ | 초대 수락 → 탁구장 연동 |
