# Design work with checkpoints

Use this extension for substantial UI work. Keep the existing project system and the user's requested output format. The checkpoints below are completion criteria, not requests for permission at every stage.

## Scope and source of truth

Before generating many screens, establish the audience, main action, requested screens, relevant states, deliverable format, exact destination, editability, and observable success criteria. Resolve these from the request and source files. State reasonable assumptions; ask only about material unresolved choices. A wireframe is optional unless requested or required by the assignment.

Keep design decisions in the project's existing `DESIGN.md`. Name one authoritative token source, which may be a code token file or a Figma variable collection. Keep requirements in the supplied brief/PRD. Do not copy values into several independently maintained rule files. Derived exports should say where they came from.

For an existing product, inspect its current components and states before creating new ones. References support layout and interaction decisions; record the observed pattern, source, and how it serves this product. Use supplied references, accessible websites, or existing connected research tools. Do not invent research, require a paid reference service, or enforce an arbitrary reference/screen count.

## Checkpoints proportional to the task

| Stage | Evidence needed to continue |
| --- | --- |
| Understand | Main task, output destination, scope, and success criteria are clear enough to act. |
| Structure | Each requested screen has a main action and relevant loading, empty, error, long-content, or validation states. Record transitions for interactive work. |
| Direction | A representative screen demonstrates the actual layout, hierarchy, copy, and key states using a minimal token set. Inspect the rendered result. |
| Expand | Reuse the chosen direction, semantic tokens, components, and instances across only the requested scope. |
| Verify | Inspect final rendered output and record the relevant native-structure or interaction checks against the current source. |

When direction is open and comparison would change the decision, offer a small number of meaningfully different concepts. Do not generate extra concepts when the user supplied a direction or delegated the choice. Record an agent-selected direction as agent judgment, never as user approval. Continue authorized work automatically after checks pass. Preserve a user's explicit stop/approval boundary when one exists.

One agent may perform the roles sequentially. Role separation does not itself require subagents, switch models, or create access controls. Use subagents only when the current task separately authorizes them. If interrupted, record the last verified stage, output locations, unresolved issue, and next action in the existing project notes.

## Build from reusable native parts

- Reuse the project's icons or an established icon library with the appropriate license. Preserve original brand assets; do not approximate them with hand-drawn substitutes.
- Use semantic color roles and shared type/spacing/radius values. In Figma, bind supported properties to variables and use text styles and component instances where appropriate.
- For Figma writes, load the installed `figma:figma-use` skill and the matching generate-design or generate-library skill. Load create-new-file before creating a file. Resolve the exact requested file/page first; an example URL is not the destination.
- Verify Figma editability from native text, layout, component, and variable data plus rendered screenshots. An image pasted on a canvas does not prove native editability. Follow any explicit user request for raster output instead of imposing this workflow.
- For web/app implementation, verify the main interaction, keyboard path, responsive reflow, realistic long content, and relevant error recovery. A Figma screenshot alone does not establish browser behavior.

## Evidence check for substantial work

Use the project's existing checks if they already verify these properties. Otherwise, use [the manifest starter](../assets/design-evidence.template.json) with [the read-only verifier](../scripts/verify-design-evidence.mjs). Keep the filled manifest and evidence in the project's normal work/QA location. This check is for final evidence consistency; it is not needed for every small edit.

1. Set `target.kind` to `web` or `figma` and `target.location` to the actual delivered location. For a combined deliverable, use one manifest per target.
2. Set `sources` to local paths relative to the project root covering the brief/design contract, authoritative tokens, and affected implementation. For Figma, include a freshly exported native snapshot with its exact file key, node IDs, variables, instances, and bounds. Refresh that export after the last mutation and check the live destination before delivery.
3. Run `node <skill>/scripts/verify-design-evidence.mjs <manifest> --root <project> --fingerprint` at the source version being tested. It prints the current fingerprint and hashes without modifying files or marking checks passed.
4. Perform the actual inspections. For each required check, record `status`, a concise `reason`, `inputFingerprint`, and the actual evidence file paths and SHA-256 hashes. Include observed actions/results, dimensions or node IDs where relevant. At least the visual review uses a screenshot. `not-applicable` requires a specific reason and cannot replace visual review or Figma native editability.
5. Run the verifier without `--fingerprint`. Exit 0 means the recorded evidence is complete and still matches the tracked local files. Exit 1 identifies missing, failed, malformed, or stale evidence. Fix the underlying issue and repeat only affected inspections; do not refresh hashes merely to make a check green.

Required IDs for **web**: `visual-review`, `main-flow`, `responsive`, `keyboard`, `content-states`.

Required IDs for **Figma**: `visual-review`, `native-editability`, `token-bindings`, `component-reuse`, `content-states`.

Add project-specific IDs in `additionalRequiredChecks` when the brief requires them. Keep inapplicable default checks with a reason rather than silently deleting them. Evidence paths and sources must resolve to files inside the project root.

The verifier checks records, file existence, and fingerprints. It cannot judge design quality, authenticate a reviewer's claim, detect an untracked dependency, or know whether a remote Figma file changed after export. It does not enforce MCP permissions, block all agent tools, prove deployment, or establish WCAG conformance. Actual tool-based inspection is still required. Calling this script a security boundary would be incorrect.

## Source

Adapted as a small extension to the existing workflow after reviewing the Huddling Club video: https://www.youtube.com/watch?v=yQcR1Dz5UDA (14:40, 19:54, 25:52, 1:07:59, 1:16:58, 1:26:49). The publisher's project-specific example is https://github.com/figmatutor-info/designflowharness-codex . Its mobile example, character-image policy, and mandatory delegation are not defaults for this user's unrelated work. This extension and verifier were authored locally; the upstream project was not installed wholesale.
