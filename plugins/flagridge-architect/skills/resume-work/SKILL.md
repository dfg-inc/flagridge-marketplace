---
name: resume-work
description: "Continue Architect work in a new chat. Use when the user says to continue the task, pick up where it stopped, or resume. Finds the current Work Item, loads its saved state, tells the user where the architecture stands and proposes the next step. Asks which one when several are candidates. Never claims to remember the earlier conversation. For resuming a Jira Epic materialization use resume-architecture."
---

# Resume work (Architect)

If `flagridge_doctor` is not available: stop with `FLAGRIDGE_RUNTIME_UNAVAILABLE`.

1. `flagridge_session_start` with `role: "architect"` (or `flagridge_workflow_status`). Read `resume` / `briefing`.
2. If `selectionRequired` or `resume.choose` is set: list the Work Items (id, title, phase) and ask which to continue. Select it (`select-work-item`) or pass `workItemId` from then on. Never guess between candidates.
3. Tell the user, from the briefing only: the Work Item, its stage, what the BA handed over, what is decided and what is pending (decisions, services, contracts, work packages), open questions, repositories, and the last session note. A contract that is only proposed is not agreed; say so.
4. Say plainly that the earlier chat is not restored: what was recorded in Flagridge is available; anything that was only said in chat must be repeated.
5. Propose `next.summary` as the next step, using `next.skills`. Let the user confirm or change direction. Record what you did at the end of the session with `log-session` (summary and `nextAction`) so the next chat starts from it.

If there is no Work Item, start one (`local-workflow`). To continue a Jira Epic materialization (preview, approval, apply), use `resume-architecture`; this skill does not replace it.
