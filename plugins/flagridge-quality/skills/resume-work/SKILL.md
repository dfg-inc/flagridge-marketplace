---
name: resume-work
description: "Continue Quality work in a new chat. Use when the user says to continue the task, pick up where it stopped, or resume. Finds the current Work Item, loads its saved state, tells the user what was verified, what is stale and what is left, and proposes the next step. Asks which one when several are candidates. Never claims to remember the earlier conversation. For resuming the review of a Work Package from persisted evidence use resume-qa."
---

# Resume work (Quality)

If `flagridge_doctor` is not available: stop with `FLAGRIDGE_RUNTIME_UNAVAILABLE`.

1. `flagridge_session_start` with `role: "quality"` (or `flagridge_workflow_status`). Read `resume` / `briefing`.
2. If `selectionRequired` or `resume.choose` is set: list the Work Items (id, title, phase) and ask which to continue. Select it (`select-work-item`) or pass `workItemId` from then on. Never guess between candidates.
3. Tell the user, from the briefing only: the Work Item, its stage, which requirements have a current PASS, which failed, which are stale or missing evidence, which repositories were not verified, and the last session note. A verdict made before the user changed a requirement is stale; verify against the current revision.
4. Say plainly that the earlier chat is not restored: what was recorded in Flagridge is available; anything that was only said in chat must be repeated. Do not verify from the Developer's notes; run the checks again.
5. Propose `next.summary` as the next step, using `next.skills`. Let the user confirm or change direction. Close the session with `log-session` (summary and `nextAction`) so the next chat sees what was verified and what is left.

If there is no Work Item, start one (`local-workflow`). To continue the review of one Work Package from persisted evidence (review, preview, apply to Jira), use `resume-qa`; this skill does not replace it.
