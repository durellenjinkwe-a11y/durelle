# Product judgment

**When to use:** Before implementing any UI change that modifies the user's task,
default, scope, consequences, navigation, interaction surface, or reachable states.
Also for any material product/flow change, Shape/Implement/Harden mode, or a
Review that requires judgment beyond component styling.

**Decision authority:** Repository-canonical guidance (this skill, AGENTS.md,
Geist component APIs), accepted product decisions with stable evidence, verified
adjacent shipped patterns. The user's explicit goal is first.

**Scope:** Every screen that changes what a viewer watches, finds, resumes,
configures, or chats about. Excludes backend-only data changes with no
user-visible effect and generated-code modifications.

**Brief template** — fill per surface:

| Field | Description |
| --- | --- |
| **User** | Viewer / viewer’s persona. |
| **Job** | What the viewer is trying to accomplish (e.g. "watch a live channel", "resume a series", "create a chat room", "add a channel to favorites"). |
| **Current behavior** | Exact step-by-step path today, including widgets, labels, API calls, and states (loading / empty / error). |
| **Desired outcome** | Desired new behavior or improved path. |
| **Success signal** | What signals that the change solved the problem (e.g. playback starts within 3 s, viewer sends first message, viewer saves a favorite). |
| **Non‑goals** | Explicit scope exclusions (e.g. "no change to backend", "no new subscription model", "no RTL support for now"). |
| **Object** | The concrete product object involved (Channel, Series, Episode, ChatRoom, Favorite). |
| **Scope** | Which screens/components are in‑scope and which are out‑of‑scope. |
| **Action** | What concrete UI change is proposed (new widget, flow, label, interaction). |
| **Consequence** | What the viewer must understand or may lose because of this change (e.g. "loss of live rewind", "extra step to set display name"). |
| **Reversibility** | Can the change be undone without data loss? |
| **Permissions** | Viewer‑level permissions needed (e.g. "can create room", "cannot edit another’s message"). |
| **Open decisions** | Choices that still need product / design review. |

Record the filled brief in the relevant screen’s git history or a `product-judgment.md` file next to the code. This makes decisions traceable when the skill later produces rules or when a reviewer questions a change.
