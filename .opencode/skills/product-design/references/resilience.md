# Resilience

**When to use:** Any flow involving network calls, playback, messaging sync, pagination, search, or local persistence; or when hardening a screen.

**Scope:** Live catalog/EPG/resolve, TMDB catalog/detail, VOD source/resolve, ntfy send/poll, favorites/local storage.

## States to cover

- **Loading:** show progress without layout jump; keep existing content when refreshing.
- **Empty:** explain why empty and give the next useful action.
- **Error:** human message + retry; preserve user input.
- **Offline/timeout:** distinguish "injoignable" from "aucun résultat".
- **Partial data:** render what is valid (missing logo, EPG, poster, runtime, description).
- **Stale/retry:** retry must re-run the actual operation.

## Durelle-specific

- **Live playback:** resolve can fail; CDN fallback may 403. Keep raw URL fallback. Surface "Chaîne indisponible" with retry; do not crash.
- **VOD resolve:** multi-hop client-fetch (<=32). Show "Préparation du flux…" while resolving; on failure close dialog and show actionable error.
- **EPG:** timestamps are UTC Z; display with `.toLocal()`. Missing EPG must not block playback.
- **Catalog pagination:** keep loaded items on next-page failure; show inline retry.
- **Images:** broken/missing posters/logos use neutral placeholder, never broken-image icon spill.
- **Messaging:** rooms are public (ntfy.sh). Poll failures show non-destructive sync warning when messages exist; full error+retry when none. Preserve draft text on send failure.
- **Favorites/rooms:** local persistence errors should be reported; do not silently lose the user's action.
- **Long text:** French titles, channel names, and messages can be long; clamp lines and handle overflow.