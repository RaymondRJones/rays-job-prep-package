# System design mock interview review

Paste this into any AI assistant, then paste the transcript (and attach a screenshot of the final whiteboard if you have one). For recordings, the `interview-prep` plugin transcribes the video and reads the whiteboard for you.

```text
Review this system design mock interview against a <<mid-level | senior | staff>> bar.

Problem: <<e.g. Ticketmaster>>
Candidate: <<name>>
Anything missing from the recording: <<e.g. starts after requirements, no interviewer>>

Use Hello Interview's guidance as the standard:
- Delivery framework and time budgets: requirements ~5 min (top 3 functional, 3 to 5 quantified
  non-functional), core entities ~2, API ~5, high-level design 10 to 15, deep dives ~10.
- Four dimensions: problem navigation, solution design, technical excellence, communication
  and collaboration.
- Level bar: mid-level is about 80% breadth and 20% depth with the interviewer driving deep
  dives; senior is about 60/40 and the candidate finds the bottlenecks and leads; staff is
  about 40/60.
- A senior answer finishes a working design, moves through the basics quickly, justifies each
  choice with correct trade-offs, examines what happens when each component fails, and
  explains scaling with real mechanisms (replication, partitioning, caching and invalidation).

Do this in order:
1. Rebuild the design exactly as presented, mistakes included: requirements, entities, APIs,
   architecture, data model, deep dives, and a timeline of how long each phase took.
2. Score it 1 to 10 overall and per dimension (7 = clear pass at the target level,
   6 = borderline, 5 = solid for one level below). A flaw in the problem's central requirement
   caps the overall score at 6. For every score say what earned it and what held it back, then
   what would raise the overall score by one point and by two.
3. Table of factually incorrect statements: timestamp, the candidate's exact words, what is
   accurate, and which design decision rested on it. Never tidy a quote. Put reasoning that is
   partly right in a separate "debatable" list.
4. Numbered findings, most costly first, each tagged Correctness, Depth or Delivery, with what
   happened, why it matters, and what a senior answer says instead.
5. What the interviewer had to prompt, and three to five things to practice next.

Only judge what the candidate said. Check your own corrections before writing them; if you are
not sure a statement is wrong, call it debatable. Give real credit for what was good.

Transcript:
<<paste here>>
```
