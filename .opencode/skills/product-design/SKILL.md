---
name: product-design
description: >-
  Single entry point for user-facing product design and implementation in the
  Durelle Flutter app (lib/). Use whenever work changes what a user sees,
  understands, chooses, or does: shaping a flow, building or redesigning a
  screen, reviewing a diff or screenshot, fixing copy, hierarchy, layout,
  interaction, accessibility, responsive behavior, or loading/empty/error/
  permission/destructive states. Trigger on design, UX, UI, usability, flow,
  écran, interface, ergonomie, polish, simplify, audit, review, fix. Applies to
  live TV, VOD catalogs/details/player, search, favorites, messaging, and
  settings. Skip backend-only or data-layer work with no user-visible effect,
  tests with no shipped UI impact, and generated/build files.
---

# Durelle Product Design

Make the interface correct for the viewer, the product, and the platform.
Working code is not enough: choose the right interaction, make scope and
consequences clear, cover reality beyond the happy path, and verify the
rendered result.

## Operating contract

- **Start with the job, not the pixels.** Identify who is acting (viewer),
  what they are trying to do (watch, find, resume, chat, configure), the object
  involved (channel, series, episode, room, favorite), and what changes.
- **Define the outcome before the output.** State the user problem, desired
  behavior, success signal, and non-goals before picking widgets.
- **Use evidence, not taste.** Trace decisions to shipped patterns, verified
  API behavior, platform conventions (Material 3, iOS), or accepted decisions.
- **Separate facts from decisions.** Mark assumptions and unresolved product
  choices; do not hide them in implementation details.
- **Choose the smallest coherent intervention.** Prefer better defaults,
  behavior, or reuse over new settings, screens, or abstractions.
- **Decide before decorating.** Resolve information architecture, widget
  semantics, interaction, and state behavior before styling or rewriting copy.
- **Design every reachable state.** Loading, empty, sparse, populated,
  validation, error, permission, offline, stale, destructive, and responsive.
- **Verify the real surface.** Source inspection establishes behavior only.
  Run the app (`flutter run`) or inspect screenshots for visual and interaction
  quality. Never claim visual verification from code alone.

## Request modes

Resolve the mode from the verb before acting.

| Mode | Typical request | Behavior |
| --- | --- | --- |
| Shape | "Comment ça devrait marcher ?", flow brief | Frame problem and evidence, compare alternatives, define flow/states/acceptance criteria. Do not edit unless asked. |
| Implement | "Construis", "corrige", "améliore", "applique product-design" | Resolve material decisions, then implement the smallest coherent end-to-end change. Do not absorb unrelated findings. |
| Review | "Audite", "critique", "qu'est-ce qui cloche ?" | Inspect source and rendered evidence, report prioritized findings. Do not edit unless asked. |
| Copy | "Corrige les textes", "réécris ces erreurs" | Edit user-facing French copy and accessible names only. Report structural blockers without broadening scope. |
| Harden | "Polish", "prêt pour la prod", "gère les cas limites" | Preserve settled direction while fixing states, resilience, responsive, accessibility, and finish defects. |

When intent is ambiguous, use the narrowest mode supported by the verb. A
route or screenshot identifies scope; it does not authorize edits.

## Decision authority

Resolve conflicts in this order:

1. The user's explicit goal and constraints.
2. Verified user/product evidence and API truth.
3. Repository guidance: `AGENTS.md`, this skill, and its references.
4. Accepted product/design decisions with stable evidence.
5. Verified adjacent shipped patterns in Durelle.
6. General interface heuristics.

## Workflow

1. **Set scope and mode.** Name the surface (`lib/features/...`) and mode.
2. **Load product context.** Read the relevant screen, data model, and
   provider. Confirm what the API actually returns before promising a state.
3. **Model the product decision.** For Shape, Implement, Harden, or a material
   flow change, read `references/product-judgment.md` and write a short brief:
   user, job, current behavior, desired outcome, success signal, non-goals,
   object, scope, action, consequence, reversibility, permissions, open
   decisions.
4. **Map the surface and states.** Inventory entry points, regions, overlays,
   transitions, exits, and return paths. Map only reachable states.
5. **Load routed references.**

   | Need | Load |
   | --- | --- |
   | Product/flow/widget decision | `references/product-judgment.md` |
   | Visual change or full review | `references/interface-quality.md` |
   | Copy or accessible names | `references/copy.md` |
   | Offline, errors, extreme data, playback failure | `references/resilience.md` |
   | Durelle-specific rules and patterns | `references/rules.md` |

6. **Decide, then implement.** Be able to answer: what user problem does this
   solve, why this widget, what consequence must the interface communicate,
   which evidence supports it, what is the smallest coherent change?
7. **Verify.**
   1. Confirm the primary job and acceptance criteria.
   2. `flutter analyze` — must be 0 issues.
   3. `flutter test` — must pass.
   4. Inspect compact (< 900 px) and wide (>= 900 px) layouts.
   5. Exercise every materially changed reachable state.
   6. Check touch targets, focus order, long French strings, and overflow.
   7. For playback changes, verify HLS start, headers, and fallback behavior.

## Durelle standards

- Primary task and primary action must be unmistakable on every screen.
- Dark Material 3 theme; accent `#DD916A` for primary actions and selection,
  not for large fills. Use `surface`/`surfaceContainerHighest` for structure.
- Five primary destinations maximum: Direct, Séries, Recherche, Messages,
  Favoris. Use `NavigationBar` below 900 px and `NavigationRail` at or above
  900 px. Settings is secondary, reached from Favoris or the rail.
- Use navigation for navigation, actions for actions, and bottom sheets for
  contextual choices (sources, channel details). Do not nest modals.
- Prefer inline disclosure and strong defaults over adding settings.
- Destructive actions name the object and consequence, and offer undo when
  honestly possible. "Vider les favoris", "Quitter le salon".
- Preserve user input through validation and recoverable errors.
- Keep loading button labels stable; show progress without layout jumps.
- Use hierarchy, spacing, and alignment before adding containers or borders.
- Every icon-only control needs a tooltip or semantic label in French.
- API/network errors show a human sentence plus a retry; never expose raw
  exception text without context.
- Do not add decorative motion or copy that does not clarify structure, state,
  or brand intent.

## Review output

Lead with findings, ordered by user impact:

- **P0:** blocks the primary task, severe accessibility failure, or causes
  unrecoverable harm.
- **P1:** likely task failure, misleading consequence, missing critical state,
  or major responsive/accessibility defect.
- **P2:** meaningful friction, inconsistency, weak hierarchy, or recoverability
  issue.
- **P3:** minor craft or consistency improvement.

For each finding include: file/line or rendered location, verification status,
canonical source, user consequence, and the smallest concrete fix.

## Integrity

- Add or change a rule only after verification and human acceptance.
- Record scope, rationale, evidence, exceptions, and a bad/good example.
- Prefer the narrowest destination: canonical reference, rule, or coverage gap.
- Keep deterministic checks (`flutter analyze`, tests) separate from judgment.
- Never promote one screenshot or one shipped file into a universal rule.
