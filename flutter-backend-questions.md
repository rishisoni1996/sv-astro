# Lumen Backend — Open Questions from Flutter

Status legend: ✅ resolved · ⏳ open · 🆕 new ask

All questions for **Phase 1** (auth + users + onboarding) are now resolved.
This file is kept for reference; future phases (dreams, interpretations, etc.)
can append new sections.

---

## ✅ 1. Birth chart computation from onboarding answers

**Backend:** `submitQuizStep` only stores raw `answer` JSON in
`onboarding_answers`. Birth chart is **not** auto-touched by that path.

**Resolution:** Superseded by **#7 → Option A** below — backend will
auto-upsert the birth chart once both step 5 + step 8 answers exist. FE
does not need to call `PUT /users/me/birth-chart` after onboarding.

---

## ✅ 2. Submitting only a subset of the 8 onboarding steps

**Backend:** Subset is fine. No completeness gate exists in code.

**FE:** Continues to submit only steps 1, 3, 5, 8.

---

## ✅ 3. Detecting onboarding completion on `/users/me`

**Backend:** No flag today. Offered to add `onboardingStepsCompleted: number[]`
on `/users/me` if FE needs resume-flow routing.

**FE decision: defer.** Reasons:
- Current funnel is sequential (quiz → register → replay → home), so
  partial-onboarding is rare in practice.
- Replay errors are logged client-side (`ONBOARDING_REPLAY` log channel).
- Cosmic / `/you` already fall back to mock data when `birthChart` is null,
  so a partially-onboarded user is still functional.
- We'll re-ask once we hit a concrete UX requirement that needs it
  (e.g. a "redo onboarding" entry point in settings, or a "your birth
  chart needs more info" banner driven by per-sign nulls).

---

## ✅ 4. Confirming the `answer` payload shapes

**Backend:** Column is JSONB, anything goes. **However**, step 5 + step 8
keys must stay stable since Option A reads them straight out of the JSONB:

- Step 5: `birthDate`, `birthTime`
- Step 8: `birthLocation`

**FE:** Keys locked. Treat any rename to those fields as a breaking change
that needs coordinated release with backend.

Current shapes:

| Step | `answer` shape |
| ---- | -------------- |
| 1 | `{ "identity": "Woman" }` |
| 3 | `{ "intentions": ["I want to understand my dreams", "Feel more connected to myself"] }` |
| 5 | `{ "birthDate": "1995-03-14", "birthTime": "04:32" }` (birthTime omitted if not picked) |
| 8 | `{ "birthLocation": "Brooklyn, NY" }` |

---

## ✅ 5. Replay idempotency

**Backend:** Yes, idempotent on `(userId, step)`. DB-level unique index
prevents duplicate rows even under a race.

**FE:** Parallel replay-after-register is safe.

---

## ✅ 7. Sign computation — Option A landed

**Backend:** Skeleton merged this branch — migration + `AstrologyModule`.
Birth chart is auto-upserted from inside `submitQuizStep` once steps 5 + 8
are both present. **Per-sign nullable failure mode**: if a downstream step
fails (e.g. geocoding fails → rising sign null but sun/moon present), the
chart is upserted with the partial data and individual sign fields can be
null independently.

**FE changes made in response:**
- `BirthChart.sunSign` / `moonSign` / `risingSign` now typed as `String?`
  (was non-nullable `String`). Cosmic + `/you` UIs will need to handle each
  sign independently when they're wired up — no "whole chart present or
  fully absent" assumption.
- `toJson` now omits null sign keys (matches the partial-write pattern).

**FE flow:** Quiz → register → replay 4 onboarding POSTs (parallel) → next
`/users/me` fetch returns a populated (possibly partial) `birthChart`. No
explicit `PUT /users/me/birth-chart` call needed.

---

## 🆕 6. Out-of-scope this pass — for awareness

Remaining 7 modules (dreams, interpretations, patterns, readings, guidance,
subscriptions, real Google/Apple OAuth) are deferred to follow-up FE
passes. No new backend asks based on the current spec.
