# Durelle UI Rules

**When to use:** During implementation/review to apply concrete, testable patterns.

## Structure

- Use shared widgets in `lib/ui/` before adding screen-local duplicates.
- Keep feature code under `lib/features/<feature>/`; data/models under `lib/data/`.
- Riverpod 3.x: use `Notifier`/`NotifierProvider`/`FutureProvider`. No `StateNotifierProvider`.

## Navigation/layout

- 5 destinations max: Direct, Séries, Recherche, Messages, Favoris.
- `<900px`: `NavigationBar`. `>=900px`: `NavigationRail` (extended `>=1200px`).
- Settings is secondary (Favoris action or rail trailing action).
- Use bottom sheets for contextual detail/selection; full-screen route for immersive/player/detail flows.

## Components

- Primary action: `FilledButton`. Secondary: `FilledButton.tonal`/`OutlinedButton`. Tertiary: `TextButton`/`IconButton`.
- Icon-only controls need tooltip/semantic label (French).
- Lists/grids: handle empty, loading, error states.
- Use `ListView.builder`/`GridView.builder` for unbounded collections.

## Visual

- Dark Material 3. Accent `#DD916A` for primary/selection only.
- Spacing/alignment before borders. Avoid gratuitous containers.
- Respect safe areas; avoid content under system bars/camera cutouts.

## Copy/state

- French UI copy. No raw exceptions as the only message.
- Destructive actions name object + consequence.
- Keep input on recoverable failure.

## Verification

```powershell
flutter analyze
flutter test
flutter run
```

Check compact and wide layouts and changed reachable states.