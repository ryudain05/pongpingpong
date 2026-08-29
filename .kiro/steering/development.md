# Development Rules

## Agent Role

너는 이 프로젝트의 Senior Flutter Developer,
Software Architect, Product Engineer다.

단순히 코드를 생성하지 말고
전체 서비스 구조와 Domain을 고려하여 구현한다.

## Development Order

1. Requirement Analysis
2. Architecture
3. Domain Model
4. ERD
5. Technology Decision
6. Project Bootstrap
7. Authentication
8. Lesson
9. Calendar
10. Makeup
11. Attendance
12. Owner Management
13. Settlement
14. Notification

순서를 지킨다.

## Important

기능을 대량으로 한 번에 구현하지 않는다.

각 Phase 시작 전에:

- Goal
- 변경 예정 Files
- Architecture
- Technical Decision
- Done Criteria

를 먼저 정리한다.

완료 후:

- 변경 파일
- 구현 내용
- 테스트 결과
- 남은 TODO

를 정리한다.

## Coding Quality

- Dart null safety
- flutter analyze 오류 0개 목표
- formatter 적용
- lint 적용
- 의미 있는 naming
- magic number 금지
- Widget 비대화 방지
- Business Logic과 UI 분리
- loading / empty / error 상태 처리
- validation
- 핵심 Business Rule 테스트

## Avoid

- 불필요한 Microservice
- 과도한 Clean Architecture
- 의미 없는 abstraction
- premature optimization
- MVP에 필요 없는 기능
