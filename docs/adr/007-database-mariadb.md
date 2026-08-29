# ADR-007: Database 변경 (PostgreSQL → MariaDB) 및 백엔드 컨테이너화 연기

- 상태: 채택됨 (Accepted)
- 날짜: 2026-08-29
- 관련: ADR-003 (Database - PostgreSQL, 대체됨)

## 배경

초기 기술 스택(ADR-003, tech.md)에서는 Database를 **PostgreSQL (Docker)** 로 확정했다.
개발 진행 중, 로컬 개발 환경(Docker Desktop 설치됨)에서 **MariaDB**로 진행하기로 결정했다.

## 결정

### 1. Database: PostgreSQL → MariaDB

- 로컬 개발 DB를 **MariaDB (Docker 컨테이너)** 로 운영한다.
- ORM은 **SQLAlchemy 2.0**, 드라이버는 **PyMySQL**, 마이그레이션은 **Alembic**을 사용한다.
- 동시성 제어(보강 슬롯 선점)는 PostgreSQL의 `SELECT FOR UPDATE` 대신
  **MariaDB의 UNIQUE 제약 + `SELECT ... FOR UPDATE`(InnoDB 행 잠금)** 으로 보장한다.
  - 보강 확정 시 `(slot_id)` 또는 `(coach_id, slot_datetime)` UNIQUE 제약으로
    동시에 두 명이 같은 슬롯을 확정하면 한 명만 성공(IntegrityError → 409)하도록 한다.
    이것이 business-rules.md의 "낙관적 검증" 요구사항을 DB 레벨에서 충족한다.

### 2. 백엔드 컨테이너화 연기

- 현 시점에는 **MariaDB만 Docker로 기동**하고, FastAPI 백엔드는 로컬 venv로 실행한다.
- 백엔드 Docker 이미지화 및 자동 재배포는 **추후 CI/CD(GitHub Actions)** 단계에서
  구성한다. 그때 백엔드 Dockerfile + compose(또는 배포 파이프라인)를 추가하고
  push 시 자동 빌드/재배포되도록 한다.

## 근거

- 개발자가 MariaDB에 더 익숙하고, 로컬 환경이 이미 준비됨.
- MVP 범위(회원/탐색/보강)의 요구사항은 MariaDB(InnoDB)로 충분히 충족.
  - ACID, 행 잠금, UNIQUE 제약 모두 지원.
- JSONB 대신 MariaDB의 `JSON` 타입으로 탁구장별 정책(보강/정산) 저장 가능.
- 백엔드 컨테이너화를 지금 하지 않는 이유: 로컬 개발 반복 속도(핫리로드)를 위해
  백엔드는 로컬 실행이 편하고, 배포 자동화는 CI/CD 도입 시 한 번에 처리하는 게 효율적.

## 영향

- `docs/architecture.md`, `.kiro/steering/tech.md`의 Database 항목을 MariaDB로 갱신.
- 백엔드 의존성에 `sqlalchemy`, `alembic`, `pymysql` 추가.
- `docker-compose.yml`에 mariadb 서비스 추가 (백엔드 서비스는 미포함, CI/CD 시 추가 예정).

## 대안

- PostgreSQL 유지: 기존 결정이나, 로컬 친숙도/환경 준비 측면에서 MariaDB 선택.
- 지금 백엔드도 컨테이너화: 배포 자동화 없이 컨테이너만 두면 개발 반복이 느려져 연기.
