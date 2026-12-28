---
name: orchestration
description: Coordinate the planner, coder, and reviewer subagents to deliver a feature or change end to end (plan, implement, review, fix). Use when the user asks to build, add, or change something non-trivial in this repo, or says "orchestrate" or "use the agents".
---

# Orchestration

Run work through three subagents in order, defined in `.claude/agents/`: **planner → coder → reviewer**, looping coder ↔ reviewer until approved. You are the coordinator: delegate, pass context, and report. Do not do the agents' jobs yourself.

Skip this skill for trivial edits (typos, one-line fixes). Just make them.

## Workflow

1. **Plan.** Spawn `planner` with the user's request. It writes `.claude/prompts/<name>.md`.
   - If it reports blocking questions, ask the user before continuing.
   - Show the user the plan path and summary. **Wait for approval** before any code is written, unless the user already said to proceed.

2. **Implement.** Spawn `coder` with the plan path. For large plans, assign a few steps at a time instead of all at once. The coder returns changed files and test results.

3. **Review.** Spawn `reviewer` with the plan path. It returns `APPROVE` or `CHANGES REQUESTED` with findings.

4. **Fix loop.** On `CHANGES REQUESTED`, spawn `coder` again with the blocker and should-fix findings verbatim, then re-run `reviewer`. Cap at **3 rounds**. If still not approved, stop and give the user the open findings.

5. **Report.** Tell the user: what was built, files changed, test results (as actually reported, including failures), and any unresolved findings. Do not commit or push unless asked.

## Rules
- Each subagent starts cold. Every prompt must include the plan path, the exact scope, and any user decisions made so far.
- Run agents sequentially. Each depends on the previous one's output.
- Never relay "tests pass" unless an agent reported running them. If unsure, run them yourself.
- Never let the reviewer edit code or the planner edit source. Their tool lists enforce this; do not work around it.
- If an agent's result contradicts the plan or the user's request, surface it instead of smoothing it over.
