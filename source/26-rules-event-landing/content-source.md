---
paths:
  - "src/**"
---

# Content comes from the brief only

- Every fact on the page (names, titles, times, booths, works, awards, venue details, contact, prices, seat limits) must be traceable to the content brief (`docs/event-brief.md`). If it is not there, it does not ship.
- `docs/design-reference/artifact.html` is a **layout** reference. Its copy and sample data are not a source. Use one of its strings only after the owner confirms it and it has been added to the brief.
- Missing content gets an honest pending state (hide the slot, or say "to be announced" in both languages), never a plausible-looking stand-in. No `[ระบุ]`, no lorem ipsum, no stock photos presented as real works or people.
- Change the brief only when the owner hands over new content, and in a separate commit.
