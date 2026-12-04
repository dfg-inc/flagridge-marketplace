---
description: Mutation-test the given files (or the working diff) and kill the survivors
---

Run mutation testing, then close the loop: read the survivors, write the assertions that kill them, re-run until the score stops moving.

Target: $ARGUMENTS (if empty, the files changed against `project.main_branch` from `.flagridge/qa.yml`).

## Steps

1. **Pick the tool for the layer's framework** (`layers.unit.framework`): mutant (Ruby), Stryker (JS/TS), mutmut or cosmic-ray (Python), PIT (Java), go-mutesting (Go). If the project has its own script, use it. If none is installed, say so and ask before installing anything.
2. **Measure** on the target only (whole-project runs take hours). Run it in the background and do not edit the target while it runs: most tools change files in place.
3. **Split the survivors — this matters more than the score.**
   - *Executed, unasserted*: the line ran and nothing checked the result. Only mutation testing finds this. **Fix these first** with an assertion on the result.
   - *Never executed*: a plain coverage hole. It needs a new test, not a new assertion; report it separately instead of folding it into the same estimate.
4. **Before writing a test, prove the mutant is killable.** Some survivors are equivalent (the mutation does not change behaviour): mark them as such and move on.
5. **Write the killing assertion in the existing test of that behaviour**, see it fail on the mutant and pass on the original.
6. **Re-run** and report: score before and after, survivors killed, survivors left with the reason (equivalent, coverage hole, out of scope).

The score goes into the «качество проверок» metric of `qa-coverage`; a test case is not more `verified` because of it.
