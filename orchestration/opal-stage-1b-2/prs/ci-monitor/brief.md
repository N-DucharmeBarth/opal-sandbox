# Read-only CI monitor of stage 1b

Session session_01DnfY2KB9boEqVvwdadVyGp, made on 2026-12-27 at the user's request. Set-up, prompt and use follow
`orchestration/opal-milestone-1/ci-reader.md` (branch `claude/opal-milestone-1-orchestrator`): Haiku, opened on the
upstream repository, `gh api` GET only, never messages a session; ask with `send_message`, fetch with `list_events`
(kinds `result`).

Added to that prompt: from the benchmark artifacts, every case with base, head, ratio and limit; skipped jobs and steps
that failed under continue-on-error; the wait ends early when a job fails.

A first session (session_01DnfY2KQTJVcoKptVHwcA8F, archived) was told to report with `send_message`: that stops at a
permission prompt, and it took the orchestrator's interrupt for a refusal by the user. Do not interrupt a monitor;
replace it.
