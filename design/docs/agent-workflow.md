# Agent Design-System Workflow

Use this workflow when changing visual language, design tokens, or reusable
UI components of the site.

1. Read the tokens in `design/tokens/tokens.json`.
2. Check the existing components in `app/jaspr/lib/src/components/` and the
   global styles in `app/jaspr/lib/src/theme/styles.dart`.
3. Reuse existing tokens before adding new ones.
4. If the Penpot or Figma MCP server is available, inspect the matching design
   file and components.
5. Change tokens in `design/tokens/tokens.json` and regenerate
   `tokens.g.dart` with `python3 scripts/generate_tokens.py`.
6. Update the components and their `@css` styles, using `Tokens.*` constants.
7. Run the checks from the repository root:

```bash
bash scripts/check_web.sh
bash scripts/check_contract.sh
```

For visible or behaviour-bearing changes, also run `bash scripts/check_e2e.sh`
and look at the page in a browser (`--keep` leaves the stack running at
<http://localhost:8080>).

Do not treat design-tool exports as authoritative when they conflict with
`design/tokens/tokens.json`. Resolve the conflict explicitly and update both.
