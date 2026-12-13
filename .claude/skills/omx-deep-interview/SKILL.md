---
name: omx-deep-interview
description: Use when a request is vague or ambitious and the goal, scope, or acceptance criteria are unclear ("interview me", "ask me everything", "don't assume"). Runs a one-question-at-a-time clarification interview and writes a specification before planning or implementation.
disable-model-invocation: true
---

# Deep interview

Clarify intent before planning. Turn a vague idea into a specification that says why, what, where the scope stops, and how success is checked. Works in any agent: it needs only the repository and the user.

## Use when

- The request is broad or ambiguous, or has no concrete acceptance criteria.
- The user asks to be interviewed or not to have things assumed.
- A wrong guess would be expensive (architecture, data model, public API, business rules).

## Do not use when

- The request already names files, behaviour, and acceptance criteria: use the `omx-plan` skill or implement.
- The user asks to skip clarification and start.

## Depth

| Depth | When | Rounds (max) |
| --- | --- | --- |
| Quick | small feature, few unknowns | 5 |
| Standard (default) | a feature or page family | 12 |
| Deep | architecture, money, security, data | 20 |

## Rules

- **Read first.** Before the first question, read `AGENTS.md` and the code the idea touches. Never ask for facts the repository answers; instead confirm them: "I found X in `path`; should this follow it?"
- **One question per turn**, the one with the most impact on the result, with a recommended answer and the alternatives.
- **Intent before details:** goal and users, then scope and non-goals, then constraints, then acceptance criteria, then details.
- **Pressure-test answers.** Follow a vague answer with one deeper question (an example, a boundary, a trade-off) before moving on.
- **Track clarity.** After each answer, show a short status of the five dimensions below as clear / partly clear / unclear.
- **Stop** when all five are clear, when the round limit is reached (say what is still unclear), or when the user says so.

## Clarity dimensions

1. **Goal:** why, for whom, what changes for them.
2. **Scope:** what is in; **non-goals:** what is explicitly out.
3. **Constraints:** technology, compatibility, deadlines, legal or business rules.
4. **Acceptance criteria:** observable checks that prove it is done.
5. **Decision boundaries:** what the agent may decide alone and what needs the user.

## Output

Write the specification to `tmp_ai_tools/specs/<short-name>.md` (git-ignored) and show a summary:

```markdown
# Spec: <title>

## Goal
## Scope
## Non-goals
## Constraints
## Acceptance criteria
- [ ] ...
## Decision boundaries
## Assumptions and open questions
```

Then offer the next step: the `omx-plan` skill (recommended), direct implementation for a small scope, or more questions.
