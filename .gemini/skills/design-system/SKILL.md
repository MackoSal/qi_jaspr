---
name: design-system
description: Use when changing the site's visual design, design tokens, Penpot assets, shared Jaspr components, or UI design-system docs.
---

# Design System Skill

Use this workflow for visual design, reusable components, theme tokens, and
Penpot handoff.

## Ownership Rules

- `design/tokens/tokens.json` (W3C Design Tokens) is authoritative. It is turned
  into CSS custom properties in `app/jaspr/lib/src/theme/tokens.g.dart` by
  `python3 scripts/generate_tokens.py`; never edit the generated file by hand.
- Shared components live in `app/jaspr/lib/src/components/`; global styles in
  `app/jaspr/lib/src/theme/`.
- Penpot mirrors the token names in `design/tokens/tokens.json`; do not invent
  parallel token names in Penpot.
- Prefer Locality of Behaviour over DRY. Keep component-specific styles (`@css`)
  next to the component unless there is a repeated design-system primitive.
- No new visual token without first checking for an existing token in `design/tokens/tokens.json`.
- No new UI dependency unless explicitly requested.

## Penpot Workflow

1. If Penpot MCP is available, inspect the relevant file/components before
   changing the site UI.
2. If token export is needed, export the Penpot token set as W3C Design Tokens
   JSON into `design/tokens/`.

3. If Penpot MCP is not configured, use checked-in exports under `design/` and
   state that Penpot was not available.

### Penpot Safety Rules

- Check the actual target Penpot URL/file, not a newly created local file, before
  claiming visual completion.
- Data read-back is necessary but not sufficient. Also capture a browser
  screenshot/snapshot and verify the active boards are visibly separated and not
  hidden under stale/orphan shapes.
- Penpot child shapes use page-absolute coordinates. Board-local drawing helpers
  must add `board.x` / `board.y` to every child shape and imported asset.
- Rebuilds must clear all active-page root children before drawing; otherwise
  old inventory shapes can remain on top of the new design-system boards.
- Use distinct board fills and large overview labels so the system remains
  readable at low Penpot zoom.

Expected MCP server command when configured:

```bash
npx @penpot/mcp@beta
```

## Jaspr Workflow

1. Read current tokens and components before editing.
2. Change tokens in `design/tokens/tokens.json`, then regenerate:
   `python3 scripts/generate_tokens.py`.
3. Update components and their `@css` styles in the owning page or component.
4. Run:

```bash
bash scripts/check_web.sh
bash scripts/check_contract.sh   # also checks that tokens.g.dart is up to date
```

5. For visible changes, check the page in a browser (`docker compose --profile full up`)
   and, when behaviour changes, add or update an end-to-end test in `e2e/`.

## Required Final Evidence

Report:

- Token changes, if any.
- Components and pages touched.
- Penpot source used: MCP, exported file, or unavailable.
- Commands run and results.
- Remaining visual or verification risks.
