# Design System Workspace

This folder is the repository-owned bridge between the design tool (Penpot or
Figma) and the site's styles.

**Status:** a small starter set of tokens exists (`tokens/tokens.json`); no
design has been made in a design tool yet.

## Surfaces

- `tokens/tokens.json` - design tokens in the
  [W3C Design Tokens format](https://tr.designtokens.org/format/): colours,
  font family, spacing, radii, layout width.
- `assets/` - exported design assets that are safe to commit (logos, icons).
- `docs/` - design decisions, mapping notes, and agent handoff docs.
- `penpot/` - Penpot self-hosting and MCP integration notes.
- `figma/` - Figma integration notes.

## Tooling Choice: Penpot vs Figma

This template supports both **Penpot** and **Figma**. Choose one based on the
project's needs; delete the folder of the tool you are not using.

## Source of Truth

`tokens/tokens.json` is authoritative. `scripts/generate_tokens.py` turns every
token into a CSS custom property on `:root` (`color.primary` becomes
`--color-primary`) and a typed constant in
`app/jaspr/lib/src/theme/tokens.g.dart` (`Tokens.colorPrimary`). Components use
the constants, never literal colours or sizes.

To change the look of the site, edit `tokens/tokens.json` (or export it from
the design tool), then run:

```bash
python3 scripts/generate_tokens.py
```

`bash scripts/check_contract.sh` fails when `tokens.g.dart` is out of date.

See `docs/agent-workflow.md` for the step-by-step workflow.
