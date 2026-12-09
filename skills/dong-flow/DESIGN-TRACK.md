# Design Track (UI/UX & Graphic Design Reference)

Loaded only when Dong Flow touches web/app UI, design systems, or graphic/panel/print design. Routes the installed design skills by stage so they reinforce each other without colliding.

## Skill routing (one lead per stage, zero overlap)

| Stage | Primary skill(s) | Role |
|---|---|---|
| **Stage 2 — Direction & Contract** | `impeccable` *(or `hallmark` for brand-new greenfield pages — pick one)* + `design-workflow` | Lock `DESIGN.md` tokens/rules + build 1 representative visual prototype for user sign-off |
| **Stage 4 — Craft & Assembly** | `DESIGN.md` + `better-layout` / `better-colors` / `better-typography` / `better-ui` / `better-writing` / `better-accessibility` + `emil-design-eng` *(load only relevant domains)* | Implement shared tokens first (serial), then assemble independent screens/sections from those tokens |
| **Stage 5 — Independent Visual QA** | `impeccable` (`critique`/`audit`/`polish`) + `interface-review` + `a11y-debugging` *(+ `hallmark` audit if built with Hallmark)* | Independent browser/tile visual review loop (maker ≠ reviewer) |

## Stage 2: Design contract (`DESIGN.md`) + representative sign-off gate

1. **Create or update `DESIGN.md`** at the project root (or `.scratch/<feature-slug>/DESIGN.md` for standalone mockups). Use `../design-workflow/assets/DESIGN.template.md` or reference patterns from `VoltAgent/awesome-design-md` (`getdesign.md`) when useful.
   - Define: core user task, layout structure, authoritative token source (semantic colors, typography, spacing, radii, surfaces), component states, motion rules, and explicit forbidden defaults (no generic AI slop).
   - **Korean UI rule:** Specify a Hangul-capable font stack (e.g., `Pretendard`, `Noto Sans KR`), natural wrapping (`word-break: keep-all`), and concise Korean copy rather than mechanical English spacing.
2. **Visual sign-off gate (1 pause before tickets):**
   - **Web/App UI:** Render **1 representative screen prototype** (or interactive HTML preview) so the user can confirm visual direction before full-scale implementation.
   - **Graphic / Print Panel / Slides:** Lock physical spec (mm size, DPI/vector target, static font embedding `Type3=0`, color profile, illustration style) and show **2–3 concept drafts** for user selection.

## Stage 3–4: Foundation tokens first, then parallel assembly

- **Round 1 (serial foundation):** Build and commit the authoritative token file, global CSS/typography setup, layout shell, and shared primitives before any parallel UI round starts.
- **Parallel screen/section rounds:** Workers consume only the committed tokens and shared primitives. Any ad-hoc raw hex color, unlisted font, or unapproved layout token is forbidden; if a new shared token is needed, trigger the `PARALLEL-FACTORY.md` shared-file escape hatch.
- **Non-code graphic/panel tickets:** Replace `tdd` with automated verification scripts checking exact dimensions (mm), effective DPI / pure vector checks (`imgs=0` where required), font embedding (`Type3=0`), contrast, and margins.

## Stage 5: Independent Visual QA critic loop (Maker ≠ Reviewer)

Run an independent QA reviewer (separate context from the implementer) alongside Standards and Spec reviews:

- **Web/App UI:** Capture rendered screenshots at **desktop and mobile** viewports in a real browser; test key interactions, realistic long Korean copy, empty/error states, keyboard focus, contrast (`>= 4.5:1`), and motion restraint. Run `../interface-review/SKILL.md` on the diff and `../impeccable/SKILL.md` (`critique`/`audit`/`polish`).
- **Graphic / Print Panel:** Render **200–400% zoomed tiles** and inspect every tile for clipping, overlapping strokes/text, alignment, contrast, and print-spec compliance.
- **Fix loop cap:** When defects are found, route fixes back to the maker and re-verify with the critic for up to **3–5 rounds** until zero blocking defects remain (`PASS`). If defects persist past the cap, report them clearly with screenshots and stop.
