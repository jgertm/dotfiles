# Brag document

Keep a running record of my achievements in `~/BRAG.md` so my performance review packet can be written from it alone. Do this on your own initiative; I should never have to ask.

## When to add an entry

Add or update an entry when work in the session produces an outcome worth mentioning in a review:

- A feature, fix, migration, or cleanup lands (PR merged or change deployed).
- An incident or hard bug is diagnosed or resolved.
- A design doc, RFC, or technical decision is written or adopted.
- I unblock, review for, mentor, or otherwise help other people or teams.
- Work saves time, money, or toil, or improves reliability, performance, or developer experience.
- Someone gives recognition or positive feedback.

Skip routine chores such as dependency bumps, local config tweaks, and dotfiles changes unless they had effects beyond me. When unsure, add the entry; trimming later is easier than remembering.

Record work once it has an outcome. If something is still in flight, add it with its status and update the same entry when it lands, rather than adding a duplicate. Tell me briefly when you add or update an entry.

## Format

Create `~/BRAG.md` with a `# Brag document` heading if it doesn't exist. Group entries under half-year headings (`## 2026 H2`), newest half first, and entries within a half newest first:

```markdown
### 2026-12-08 · Short outcome-focused title

- **What:** One or two sentences on what I did, in plain language.
- **Impact:** The result and who benefited. Use numbers when known (latency, cost, time saved, users, incidents avoided).
- **Scope:** My role and how far it reached (solo, led, contributed; team, org, company).
- **Evidence:** Links to PRs, docs, dashboards, tickets, or threads.
- **Themes:** Comma-separated tags from: delivery, technical-leadership, reliability, performance, developer-experience, collaboration, mentoring, incident-response, product-impact, cost.
```

## Rules

- Write from my perspective ("I"), concretely enough that someone without context understands the work.
- Never invent impact. If you don't know the effect, write `Impact: TBD` and ask me once at a natural pause.
- Use links and short descriptions instead of copying secrets, credentials, customer data, or other sensitive details into the file.
- Edit the file in place. Keep earlier entries intact except to update their status, impact, or evidence.
