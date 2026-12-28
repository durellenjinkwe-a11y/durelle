# Interface quality

**When to use:** Before implementing visual changes, layout, interaction, or state handling. In any Review mode, or when implementing Shape/Implement/Harden changes that affect widgets, navigation, spacing, or colors.

**Scope:** Widget tree, layout, theming, touch targets, focus order, responsive behavior, Material 3 / iOS conventions, navigation patterns, bottom sheet / modal behavior, form validation, accessible names, error state, loading state, empty state, and live‑playback states (seeking, buffering, error, full‑screen). Excludes pure backend changes and generated code.

**Key checks**

1. **Clear primary task and action.** The viewer must immediately understand what to do first. Use contrast, spacing, and position to make the primary action stand out (e.g. primary button for "Regarder le film", "Lancer le live", "Envoyer").

2. **Navigation vs action.** Use `NavigationBar` / `NavigationRail` for switching sections; use action icons / buttons for screen‑specific actions. Do not mix them.

3. **Material 3 / iOS conventions.** Dark theme with accent `#EB2B58` for primary states, not for large fills. Surface colors: `surface`, `surfaceContainerHighest`. Use Ge/`Geist`‑style components where available, or Material 3 equivalents. Do not manually override a component’s color/radius/shadow with arbitrary `className` or `decoration`.

4. **Touch targets.** Minimum 48 dp height/width for tappable areas; 24 dp padding around text. Avoid tiny icon-only controls without a tooltip or label in French.

5. **Focus order.** Logical tab/ focus‑move order (top‑to‑bottom, left‑to‑right). Modal bottom sheets must return focus to the triggering widget.

6. **Responsive behavior.** Compact layout (< 900 px): 5‑item `NavigationBar`, stacked columns, single‑column lists. Wide layout (>= 900 px): `NavigationRail` (extended at >= 1200 px), side‑by‑grid, two‑column details. Verify both breakpoints after any layout change.

7. **Bottom sheets / modals.** Prefer `showModalBottomSheet` for source selection, channel details, settings. Do not nest modals. When a modal closes, focus returns to the parent. Do not keep a modal open after widget disposal.

8. **Loading state.** Keep button labels stable; show a spinner inside the button without shifting layout. Do not push a new screen during loading; keep the current screen with a non‑disruptive indicator.

9. **Empty / error / sparse states.** Every screen must have a deliberate empty or error state (see `references/copy.md`). Do not leave a blank `Center(child: CircularProgressIndicator())` unless genuinely loading.

10. **Accessible names.** Every interactive control must have an accessible name (text label, tooltip, or `Semantics`). Icon‑only buttons need a French tooltip. Avoid `Semantics(label: '')`.

11. **French copy.** Use approved labels: `Direct`, `Séries`, `Recherche`, `Messages`, `Favoris`, `Regarder le film`, `Source indisponible`, `Vider les favoris`, `Quitter le salon`, `Créer un salon`, `Rejoindre un salon`, `Copier le code du salon`, `Pseudo`, `Réglages`. Do not use English terms unless the product explicitly keeps them (e.g. "TV", "Live").

12. **Destructive actions.** Name the object and consequence explicitly. Offer undo when the system can honestly support it. Example: "Vider les favoris" with confirmation. Do not use bare verbs like "Supprimer" or generic "OK" / "Confirmer".

**Reference:** Read `references/copy.md` for exact copy, `references/rules.md` for lint‑able patterns, and `references/product-judgment.md` for product‑level decisions.
