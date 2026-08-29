# Technology Stack

## Confirmed

| 항목 | 선택 |
|------|------|
| Frontend | Flutter (Dart) |
| Target | Mobile (Android 우선, iOS 확장) |
| Architecture | Feature-first + Layer 분리 |
| State Management | Riverpod (code-gen, @riverpod) |
| Router | go_router |
| Backend | Python FastAPI |
| Database | MariaDB (Docker) — ADR-007 (PostgreSQL에서 변경) |
| Authentication | OAuth 2.0 (카카오) + JWT |
| Push Notification | Firebase Cloud Messaging (FCM) |
| Calendar Package | Syncfusion Flutter Calendar |
| Local Storage | shared_preferences + flutter_secure_storage |
| Testing | Unit + Widget + Integration 단계별 |
| Infra | GCP Cloud Run + Docker |

## 기술 선택 상세 근거

→ `docs/architecture.md` 참조

## 중요

기술을 임의로 선택하여 구현하지 않는다.
위 목록에 없는 기술 도입 시 반드시 Architecture 문서에 ADR로 기록한다.
