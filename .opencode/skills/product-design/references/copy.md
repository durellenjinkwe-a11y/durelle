# Copy

**When to use:** Editing, reviewing, or adding any user-facing text: titles, labels, buttons, hints, empty/error messages, tooltips, confirmations, notifications.

**Scope:** All French UI strings in `lib/`. Excludes code identifiers, logs not shown to users, and external API content.

## Voice

- French, direct, helpful. Short sentences.
- Name the object and outcome. Avoid vague verbs.
- No blame. No "Oops", no exclamation-heavy tone.
- No internal jargon (CDN, resolve, client-fetch, ntfy, TMDB, status code) in user-facing text unless in secondary technical detail.

## Approved patterns

| Context | Preferred |
| --- | --- |
| Primary destinations | Direct, Séries, Recherche, Messages, Favoris, Réglages |
| Play | Regarder, Regarder le film, Lire |
| Retry | Réessayer |
| Search | Rechercher une chaîne / un film / une série |
| Empty favorites | Aucun favori |
| Empty messages | Aucune conversation |
| Empty search | Aucun résultat |
| Channel unavailable | Chaîne indisponible |
| Source unavailable | Source indisponible |
| Generic load error | Impossible de charger le contenu. |
| Network/load detail | include a short human reason, then offer Réessayer |
| Clear favorites | Vider les favoris (confirm with consequence) |
| Leave room | Quitter le salon (confirm with consequence) |
| Room code | Copier le code du salon |
| Display name | Pseudo |

## Rules

- Buttons describe the action: `Réessayer`, `Vider`, `Quitter`, `Créer`, not `OK`.
- Errors say what happened + what to do next.
- Confirmations name the object and consequence.
- Keep loading labels stable; do not swap label to "Chargement..." if it shifts layout.
- Use `…` only when an action opens another step/dialog; not for decoration.
- Tooltips/semantic labels are required for icon-only controls.