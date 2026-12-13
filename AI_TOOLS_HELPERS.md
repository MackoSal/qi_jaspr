# AI tools: skills and role agents

[English](#english) · [Polski](#polski)

## English

The repository ships **skills** (step-by-step workflows) and **role agents** (specialist prompts) that work in Claude Code and GitHub Copilot, and in other agents that read the same files.

### Where they are and who reads them

| Location | What | Read by |
| --- | --- | --- |
| `.claude/skills/<name>/SKILL.md` | skills | Claude Code; GitHub Copilot cloud agent and CLI |
| `.github/skills` → `.claude/skills` (symbolic link) | the same skills | GitHub Copilot in VS Code (agent mode) |
| `.claude/agents/<name>.md` | role agents (Claude agent format) | Claude Code (subagents); GitHub Copilot in VS Code (custom agents) |
| `AGENTS.md` (via `CLAUDE.md`, `.github/copilot-instructions.md`, `GEMINI.md`) | rules of the repository | every agent |

Most skills load automatically when a request matches their `description`; `omx-*` skills start only when a person asks for them (see "Names and who may start what"). In Claude Code, start a role agent by asking for it ("ask the architect agent to review …"); in Copilot, pick it in the agent selector. Any agent can use the portable form: *"Read `.claude/agents/architect.md` and act as that role."*

On Windows, git may check out the `.github/skills` link as a small text file unless symbolic links are enabled (`git config core.symlinks true`, Developer Mode). Claude Code and the Copilot cloud agent are not affected; they read `.claude/skills/` directly.

### Names and who may start what

| Prefix | Origin | Who may start it |
| --- | --- | --- |
| `omx-` (skills) | written for oh-my-codex (OMX); came through crispy-tivi `.codex/skills/` and `qi_flutter`; cleaned of OMX tools, `omx-plan` and `omx-deep-interview` rewritten | **only a person**: frontmatter `disable-model-invocation: true`; in Claude Code type `/omx-plan`, in Copilot pick it from the `/` menu |
| no prefix (role agents) | crispy-tivi `.codex/prompts/` (oh-my-codex prompts) | the person or the main agent; the Claude agent format has no switch that forbids the main agent to start them |
| no prefix | `jaspr-*`: official Jaspr skills; `design-system`, `penpot-design-system`: crispy-tivi; `commit-message`: `qi_flutter` | the person or the agent (loaded automatically when they fit the request) |

Skill and agent names may only contain lowercase letters, digits, and hyphens; a name with `_` is skipped silently by Claude Code and Copilot.

### Skills

| Skill | Use it to | Example request |
| --- | --- | --- |
| `omx-plan` | plan before implementing; review a plan; consensus with the architect and critic agents | "Plan the courses section." |
| `omx-deep-interview` | clarify a vague idea, one question at a time, into a spec | "Interview me about the newsletter feature." |
| `jaspr-fundamentals` | write Jaspr components and HTML components (official, Jaspr 0.23.5) | "Add a FAQ page component." |
| `jaspr-pre-rendering-and-hydration` | SSR, async data, `@client`, hydration (official) | "Make the stock badge interactive." |
| `jaspr-styling` | CSS-in-Dart styles (official) | "Style the cart table." |
| `jaspr-js-interop` | browser APIs and JS libraries from Dart (official) | "Add a map widget from a JS library." |
| `jaspr-convert-html` | turn existing HTML into Jaspr code (official) | "Convert this landing-page HTML." |
| `design-system` | change design tokens and shared components | "Make the primary colour darker." |
| `penpot-design-system` | build or verify design-system artifacts in Penpot | "Rebuild the Penpot token set." |
| `omx-visual-verdict` | score a screenshot against a reference image | "Compare the product page with the mockup." |
| `omx-web-clone` | recreate a section from a live URL (needs Playwright MCP) | "Recreate the pricing section of this page as a reference." |
| `omx-code-review` | thorough code review with severities | "Review the staged changes." |
| `omx-security-review` | security review (OWASP, secrets, unsafe patterns) | "Security-review the checkout flow." |
| `omx-ai-slop-cleaner` | remove generated noise without changing behaviour | "Clean up the comments in app/jaspr/lib." |
| `commit-message` | write a Conventional Commit subject from the staged diff | "Write the commit message." |

Claude Code also has built-in `/code-review` and `/security-review`; `omx-code-review` and `omx-security-review` are the repository's agent-independent checklists.

### Role agents

`architect` and `critic` always run on Claude Opus 5.5. The others have no fixed model: the agent that delegates chooses one and should take a cheaper model (for example Sonnet or Haiku) for simple tasks. Every role agent has a `<repository>` section with this repository's rules for its role, and reports open questions to the main agent instead of asking the person.

| Agent | Role |
| --- | --- |
| `analyst` | requirements analysis before planning |
| `architect` | architecture and debugging advice (read-only) |
| `planner` | strategic planning with an interview |
| `critic` | reviews plans against quality criteria |
| `executor` | implements an approved plan |
| `explore` | finds files and code patterns |
| `debugger` | root cause, regressions, stack traces |
| `build-fixer` | fixes build and compile errors with minimal diffs |
| `code-reviewer` | code review with severity-rated feedback |
| `code-simplifier` | simplifies code without changing behaviour |
| `security-reviewer` | security vulnerabilities |
| `test-engineer` | test strategy, end-to-end coverage, flaky tests |
| `verifier` | checks completion with evidence |
| `dependency-expert` | evaluates packages, SDKs, APIs |
| `researcher` | external documentation and references |
| `designer` | UI/UX design and implementation |
| `vision` | analyses images, PDFs, diagrams |
| `writer` | documentation |
| `git-master` | atomic commits, rebases, history |

### Where agents keep their work

Plans go to `tmp_ai_tools/plans/`, specs to `tmp_ai_tools/specs/`, other drafts to `tmp_ai_tools/` (git-ignored), so every agent can read what another wrote.

### Adding or changing a skill

1. Create `.claude/skills/<name>/SKILL.md` with frontmatter `name` (equal to the folder name; lowercase letters, digits, hyphens) and `description` (what it does **and when to use it**, at most 1024 characters).
2. Write the workflow so that it needs only reading the repository, asking the user, and running commands; never rely on one agent's private tools.
3. Run `bash scripts/check_contract.sh`; it validates every skill and agent file.

The `jaspr-*` skills are copied unchanged from the Jaspr repository at the pinned version (see each folder's `SOURCE.md`); copy them again when Jaspr is upgraded.

## Polski

Repozytorium zawiera **skille** (procedury krok po kroku) i **agentów-role** (prompty specjalistów), które działają w Claude Code i GitHub Copilocie oraz w innych agentach czytających te same pliki.

### Gdzie są i kto je czyta

| Miejsce | Co | Czyta |
| --- | --- | --- |
| `.claude/skills/<nazwa>/SKILL.md` | skille | Claude Code; GitHub Copilot w chmurze i w CLI |
| `.github/skills` → `.claude/skills` (dowiązanie symboliczne) | te same skille | GitHub Copilot w VS Code (agent mode) |
| `.claude/agents/<nazwa>.md` | agenci-role (format Claude'a) | Claude Code (subagenci); GitHub Copilot w VS Code (custom agents) |
| `AGENTS.md` (przez `CLAUDE.md`, `.github/copilot-instructions.md`, `GEMINI.md`) | zasady repozytorium | każdy agent |

Większość skilli ładuje się sama, gdy prośba pasuje do ich `description`. Skille `omx-*` uruchamia tylko człowiek (`/omx-plan` w Claude Code, menu `/` w Copilocie), bo mają `disable-model-invocation: true`. Agenci-role pochodzą z `.codex/prompts/` w crispy-tivi. W Claude Code agenta-rolę uruchamia się prośbą („poproś agenta architect o przegląd …”), w Copilocie wybiera się go z listy agentów. Każdy agent zrozumie formę przenośną: *„Przeczytaj `.claude/agents/architect.md` i działaj w tej roli.”*

Na Windowsie git może pobrać dowiązanie `.github/skills` jako mały plik tekstowy, jeśli dowiązania nie są włączone (`git config core.symlinks true`, tryb dewelopera). Nie dotyczy to Claude Code ani Copilota w chmurze, bo czytają `.claude/skills/` bezpośrednio.

### Skille i agenci

Listy są w tabelach powyżej (część angielska). Najczęściej przydatne:

- `omx-plan`: plan przed implementacją, z trybem konsensusu (agenci `architect` i `critic`);
- `omx-deep-interview`: doprecyzowanie mglistego pomysłu pytanie po pytaniu, wynik to specyfikacja;
- `jaspr-*`: oficjalne skille Jaspra (wersja 0.23.5) o komponentach, SSR i hydracji, stylach, interopie z JS i konwersji HTML;
- `design-system`: zmiany tokenów designu i wspólnych komponentów.

### Modele agentów-ról

`architect` i `critic` zawsze działają na Claude Opus 5.5. Pozostali nie mają stałego modelu: wybiera go agent, który deleguje zadanie, i przy prostych zadaniach powinien wziąć tańszy model (np. Sonnet albo Haiku). Każdy agent-rola ma sekcję `<repository>` z zasadami tego repozytorium dla swojej roli i zgłasza otwarte pytania głównemu agentowi zamiast pytać człowieka.

### Gdzie agenci zapisują pracę

Plany w `tmp_ai_tools/plans/`, specyfikacje w `tmp_ai_tools/specs/`, inne szkice w `tmp_ai_tools/` (poza gitem), żeby każdy agent widział, co zapisał inny.

### Dodawanie skilla

1. Utwórz `.claude/skills/<nazwa>/SKILL.md` z frontmatterem `name` (równe nazwie folderu; małe litery, cyfry, myślniki) i `description` (co robi **i kiedy go użyć**, maks. 1024 znaki).
2. Procedura może wymagać tylko czytania repozytorium, pytania użytkownika i uruchamiania poleceń; nie może zależeć od prywatnych narzędzi jednego agenta.
3. Uruchom `bash scripts/check_contract.sh`, który sprawdza wszystkie pliki skilli i agentów.

Skille `jaspr-*` są skopiowane bez zmian z repozytorium Jaspra dla przypiętej wersji (patrz `SOURCE.md` w każdym folderze); przy aktualizacji Jaspra skopiuj je ponownie.
