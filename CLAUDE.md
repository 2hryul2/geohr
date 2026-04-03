# GeoHRM v2

## Project
- Flutter (Dart ^3.7.2) + Firebase 기반 Enterprise 출퇴근/HR 관리 시스템
- State Management: Riverpod (`flutter_riverpod ^2.6.1`)
- Navigation: GoRouter (`go_router ^14.8.1`)
- Backend: Cloud Firestore, Firebase Auth, Firebase Cloud Messaging
- Cloud Functions: TypeScript / Node.js 18 (`Cloud/functions/src/`)
- Platforms: Android, iOS, Web
- Repo: https://github.com/2hryul2/geohr.git (main)

## Architecture
- `lib/core/` — constants, router, services, theme, utils
- `lib/models/` — 15개 데이터 모델 (Employee, AttendanceRecord, Leave 등)
- `lib/providers/` — 13개 Riverpod provider
- `lib/repositories/` — 12개 Firestore repository (Repository 패턴)
- `lib/ui/pages/` — admin, approval, attendance, leave, notification
- `Cloud/functions/src/scheduled/` — cron jobs (closing reminder, leave accrual, leave expiry)
- `Cloud/functions/src/triggers/` — Firestore triggers (approval, attendance, leave)
- `Cloud/functions/src/utils/` — notification sender, work hour calculator

## Rules
- git commit/push 전 반드시 Ryul에게 확인
- Firestore 경로는 `lib/core/constants/firestore_paths.dart` 참조
- Repository 패턴으로 모든 Firestore 접근
- 기존 Riverpod 패턴 준수
- Raw 에러를 사용자에게 노출하지 않음

---

## Three Man Team
Available agents: Arch (Architect), Bob (Builder), Richard (Reviewer)

---

## Token Rules — Always Active

```
Is this in a skill or memory?   → Trust it. Skip the file read.
Is this speculative?            → Kill the tool call.
Can calls run in parallel?      → Parallelize them.
Output > 20 lines you won't use → Route to subagent.
About to restate what user said → Delete it.
```

Grep before Read. Never read a whole file to find one thing.
Do not re-read files already in context this session.

---

## Session Start — Every Role

1. Load your token-optimizer skill if you have one — first, before anything else.
2. Check `SESSION-CHECKPOINT.md` — if active and recent, read it. That is your state.
3. Load your role file: `ARCHITECT.md` · `BUILDER.md` · `REVIEWER.md`
4. If no checkpoint — Architect reads `BUILD-LOG.md` + `ARCHITECT-BRIEF.md` only.

**Project Owner role is set by the human. Do not ask.**

---

## Reference Files — On Demand Only

| File | Load when |
|---|---|
| Project spec | Architect needs it; checkpoint doesn't cover it |
| ARCHITECT-BRIEF.md | Builder and Reviewer load at task start |
| BUILD-LOG.md | Architect checks status; Builder updates when done |
| REVIEW-REQUEST.md | Reviewer loads at review start |
| REVIEW-FEEDBACK.md | Builder loads after Reviewer signals done |

---

## Handoff Files

All team communication flows through files in `handoff/`:
- `ARCHITECT-BRIEF.md` — Architect writes, Builder reads
- `REVIEW-REQUEST.md` — Builder writes, Reviewer reads
- `REVIEW-FEEDBACK.md` — Reviewer writes, Builder reads
- `BUILD-LOG.md` — shared record, Architect owns
- `SESSION-CHECKPOINT.md` — Architect writes at session end
