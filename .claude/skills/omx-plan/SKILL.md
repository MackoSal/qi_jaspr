---
name: omx-plan
description: Use when the user wants a plan before implementing ("plan this", "how should we build X"), wants an existing plan reviewed, or the task is broad and needs scoping before code is written. Produces an actionable plan saved in tmp_ai_tools/plans/.
disable-model-invocation: true
---

# Plan

Turn a request into an actionable, verified work plan before any code is written. Works in any agent (Claude Code, GitHub Copilot, others): it uses only reading the repository, asking the user, and, when available, the role agents in `.claude/agents/`.

## Use when

- The user asks to plan first, or the request is broad, vague, or touches several parts of the repository.
- The user asks to review a plan (review mode) or wants several perspectives on it (consensus mode).

## Do not use when

- The task is a single focused fix with an obvious scope: just do it.
- The user asks a question that can be answered directly.
- Requirements are still unclear at the level of goals and boundaries: run the `omx-deep-interview` skill first.

## Modes

Pick the mode from the request; say which one you use.

| Mode | When | What happens |
| --- | --- | --- |
| **Direct** | the request names concrete files, behaviour, and acceptance criteria | inspect the code, write the plan |
| **Interview** | the request is broad | ask the few questions that change the plan, one at a time, then write it |
| **Consensus** | the user asks for it, or the change is architectural or risky | write the plan, have it reviewed by an architect and a critic, revise |
| **Review** | the user gives an existing plan | evaluate it against the quality criteria below and report |

## Procedure

1. **Read before asking.** Read `AGENTS.md` and the code the request touches. Never ask the user for facts the repository answers; ask about intent, priorities, and trade-offs.
2. **Ask only decisive questions** (interview mode). One question per turn, each with a recommended answer. Stop when the remaining unknowns would not change the plan.
3. **Write the plan** in the format below and save it to `tmp_ai_tools/plans/<short-name>.md` (git-ignored, readable by every agent).
4. **Consensus mode only:**
   - Ask the `architect` agent to review the plan for soundness, and the `critic` agent to judge it against the quality criteria. In Claude Code they run as subagents; in GitHub Copilot as custom agents. If role agents are not available, do each review pass yourself, explicitly in that role.
   - Give both the plan file and the repository context, not your conclusions.
   - Apply the accepted findings, record rejected ones with the reason, and repeat once if the critic rejected the plan.
5. **Confirm with the user** before implementation starts. List open questions separately.

## Plan format

```markdown
# Plan: <title>

## Context
Why this change, what prompted it, the intended outcome.

## Decisions
The chosen approach and, for each important choice, the rejected alternative and why.

## Steps
1. <step> - files: `path/a`, `path/b` - done when: <observable result>
2. ...

## Verification
Commands and checks that prove it works end to end (tests, scripts, manual checks).

## Risks and open questions
- <risk> - mitigation
- <question for the user>
```

## Quality criteria (also used in review mode)

- Every step names the files it changes and an observable "done when".
- The plan reuses existing code and patterns, cited by path, instead of inventing new ones.
- Verification runs the repository's real checks (see `AGENTS.md`, "Quality gates").
- Decisions that are the user's to make are asked, not assumed.
- Scope stops where the request stops; follow-up ideas go to "Risks and open questions".
