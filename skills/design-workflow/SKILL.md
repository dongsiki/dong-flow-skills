---
name: design-workflow
description: Build or improve web, app, and Figma interfaces with a purpose-led layout, project-specific DESIGN.md, shared tokens, representative-screen review, and evidence-backed verification. Use for UI creation, redesign, or visual refinement; not for backend-only work or unrelated writing.
---

# Purpose-led interface design

This workflow connects the user's preferred design references with the installed Better Interface and Emil Design Engineering skills. Make a useful, coherent interface and check the actual rendered result.

For a new product, substantial multi-screen work, reusable component systems, or composed Figma screens, read [references/design-harness.md](references/design-harness.md). It adds scope-aware checkpoints, a single authoritative token source, and a local evidence check. Small corrections use the shorter workflow below. Existing project workflows take precedence over introducing parallel files or checks.

## Establish the direction

Read the current request, existing UI, project instructions and any `DESIGN.md` or `design.md` first. Preserve the project's brand, framework, components and density unless changing them is part of the request.

For a new interface, identify the main user task and pick a layout that supports it. For example, comparison needs aligned attributes, task triage needs a readable list, and browsing visual work needs image-led content. Choose deliberately before adding a hero, dashboard metrics or a card grid. State a reasonable assumption briefly and continue when the user leaves the choice open.

When the user supplies references, inspect them and identify the useful relationships: information density, alignment, type hierarchy, surface structure and interaction behavior. Apply those relationships to the actual product.

Two optional references are bundled:

- [references/linear.md](references/linear.md): Linear marketing design analysis from getdesign.md. Useful for restrained, precise software presentation. It describes a marketing site; adapt its typography, layout and theme to the product being built.
- [references/vercel.md](references/vercel.md): Vercel design analysis from getdesign.md. Useful for neutral technical products and developer platforms.

Read only the chosen reference. These are independent analyses, not official brand requirements. Their promotional layouts, proprietary fonts and suggested package commands are not requirements for the user's project. Do not impose either brand on unrelated work.

## Maintain a project design contract

For substantial UI creation or redesign, create or update a concise project `DESIGN.md`. Use [assets/DESIGN.template.md](assets/DESIGN.template.md) as a starting point when helpful. For a small correction, follow the existing contract without creating extra documentation.

Record decisions that affect implementation: main task, layout, semantic colors, type roles, spacing, radii, component states, responsive behavior and motion. Reference existing tokens instead of inventing parallel ones. Resolve placeholders before delivering. Use an existing lowercase filename if the project already has one.

Name the authoritative token file or Figma variable collection in the contract. Other documents refer to it; generated CSS, JSON and previews are derived outputs. Separate primitive values from semantic roles when the project needs both, and bind repeated UI elements to the semantic roles.

For Korean interfaces, use a font stack with Hangul support, allow natural wrapping, and write concise Korean labels. Avoid mechanically applying English letter spacing or English verb order to Korean copy.

## Apply the relevant craft guidance

The following skills are installed as sibling directories. Open their `SKILL.md` files when their domain is relevant:

- `../better-layout/SKILL.md`: grouping, shared edges, content-led breakpoints.
- `../better-writing/SKILL.md`: action labels, recovery messages, terminology and empty states.
- `../better-typography/SKILL.md`: hierarchy, measure, wrapping, numeric alignment.
- `../better-colors/SKILL.md`: semantic tokens and measured contrast.
- `../better-accessibility/SKILL.md`: names, keyboard behavior, focus, touch and zoom.
- `../better-ui/SKILL.md`: surfaces, radii, icons and component polish.
- `../emil-design-eng/SKILL.md`: motion decisions and interaction feedback.

Use the fewest motions needed to communicate state. Frequent task actions should respond immediately. Honor reduced motion and keep the result understandable without animation. If the two motion references prescribe different values, keep the project's tested motion tokens and choose one coherent treatment for the component; do not alternate recipes arbitrarily.

These references inform implementation within the user's authorized request. A request to create or improve UI already authorizes ordinary implementation and fixes. Use a skill's review-only mode only when the user asked for a review.

## Inspect and refine

Render the affected screen. Verify its main interaction, realistic long text, narrow layout, keyboard path and relevant empty/error states. Check that repeated components actually share tokens and align at the same edges. Measure contrast instead of guessing. Run checks proportionate to the change and state any remaining verification limits.

For an explicit comprehensive screen audit, use `../better-interface/SKILL.md` and its domain skills. For an explicitly requested branch, commit or uncommitted-change audit, use `../interface-review/SKILL.md`. When a review is requested without edits, report findings without making source changes.

Finish with the result, what was actually verified and a concise way to inspect it. Do not claim deployment, real data persistence or tested behavior unless it was completed.
