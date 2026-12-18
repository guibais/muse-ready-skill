# muse-ready-skill

A reusable **Agent Skill** that teaches AI coding tools (Claude Code, Cursor, Codex, Antigravity, etc.) to audit and refactor **web** apps (React, Next.js, Vue, HTML) and **mobile** apps (React Native / Expo) so that personal AI agents — such as **Meta's Muse** — can read the **Accessibility Tree**, understand the interface, and perform actions reliably.

> An interface that works for screen readers works for agents. This skill treats semantic accessibility as the API an agent uses to operate your app.

## Not just for Muse

Muse is the name, not the limit. The skill applies to **any agentic AI that navigates interfaces on a user's behalf**: browser and computer-use agents (Claude, ChatGPT agent / Operator, Gemini, Copilot), mobile assistants that drive native apps, and automation frameworks such as Playwright or Maestro. They differ in how they look at the screen — accessibility tree, DOM, screenshots, or a mix — but all of them act more reliably when every control exposes a clear **role**, a unique **name**, its current **state**, and a deterministic way to trigger it. As a bonus, the same fixes improve the experience for screen-reader users.

The skill content (`SKILL.md` and references) is written in Brazilian Portuguese; AI tools read and apply it regardless of the language you prompt them in.

## Structure

```text
muse-ready-skill/
├── README.md
└── skills/
    └── muse-ready/
        ├── SKILL.md                     # main instructions (frontmatter + workflow)
        ├── references/
        │   ├── web-accessibility.md     # web patterns: roles, names, states, ARIA
        │   ├── react-native-expo.md     # RN/Expo patterns: accessibility* props
        │   └── checklist-audit.md       # P0/P1/P2 audit checklist
        └── scripts/
            └── audit-a11y.sh            # heuristic scan for suspicious code
```

## How it works

1. **Detect the stack** from `package.json` and load only the relevant reference.
2. **Run the static scan** (`audit-a11y.sh`) to list candidates by category.
3. **Audit with the checklist**, prioritizing the flows an agent would run (login, search, checkout, forms).
   - **P0** blocks the agent · **P1** confuses the agent · **P2** adds friction.
4. **Refactor** with minimal diffs: native elements first, ARIA only to fill gaps, state exposed as data, no gesture- or hover-only actions.
5. **Verify** with DevTools / Accessibility Inspector / Testing Library `getByRole`.
6. **Report** a short table of findings and fixes.

The final "agent mode" test: every critical flow must be describable using only `role "name"` steps, e.g. `textbox "Email"` → `button "Sign in"`. If a step needs coordinates, a CSS selector, an index or a gesture, the flow is not Muse-Ready yet.

## Installation

### Claude Code

```bash
# per user (all projects)
mkdir -p ~/.claude/skills && cp -R skills/muse-ready ~/.claude/skills/

# or per project
mkdir -p .claude/skills && cp -R /path/to/muse-ready-skill/skills/muse-ready .claude/skills/
```

Then ask: *"audit this app with the muse-ready skill"*.

### Cursor / Codex / Antigravity / others

These tools read instructions from project files (`AGENTS.md`, `.cursor/rules/`, etc.). Copy `skills/muse-ready` into your project and reference it:

```markdown
<!-- AGENTS.md or .cursor/rules/muse-ready.mdc -->
When working on accessibility or AI-agent readiness, follow
skills/muse-ready/SKILL.md and the references in skills/muse-ready/references/.
```

## Audit script

```bash
bash skills/muse-ready/scripts/audit-a11y.sh /path/to/project
```

Scans HTML/JSX/TSX/Vue/Svelte/Astro and React Native files (handling multi-line tags) for 17 kinds of issues — clickable `div`s without a role, images without `alt`, inputs without labels, icon-only buttons, positive `tabIndex`, removed focus outlines, `Pressable` without `accessibilityRole`, gestures without accessible alternatives, and more. Prints `file:line` per finding plus a P0/P1/P2 summary.

- Exit code `0` when nothing is found, `1` when there are findings (handy as a CI warning), `2` on usage error.
- `MAX=50` changes how many hits are listed per rule; `NO_COLOR=1` disables colors.
- It is heuristic (pattern-based): treat each hit as a candidate and confirm it in the code. Real linters (`eslint-plugin-jsx-a11y`, `eslint-plugin-vuejs-accessibility`, `eslint-plugin-react-native-a11y`, axe, Lighthouse) take precedence when available.

## License

[MIT](LICENSE)
