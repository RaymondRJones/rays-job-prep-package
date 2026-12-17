---
name: system-design-interview-review
description: Evaluate a system design mock interview or presentation against a senior-engineer bar, using Hello Interview's delivery framework, four assessment dimensions and per-level expectations. Takes a recording (mp4/mov/audio), a transcript, a whiteboard screenshot or a written design, then reconstructs the design as presented, scores it 1 to 10 overall and per dimension with reasons, quotes the factually incorrect things the candidate said next to the correct version, lists the mistakes with timestamps and evidence, and says what a senior answer would have done instead. Use whenever someone wants a system design mock reviewed, graded, scored or critiqued, asks "what did this person get wrong in their design", "is this a senior-level answer", "give feedback on my Ticketmaster / Uber / URL shortener design", or hands over a recording or transcript of a design interview or study-group session, even if they don't say "review" or "rubric".
---

# System design interview review

Review one candidate's system design interview and produce feedback they can act on. The standard is Hello Interview's published guidance: their delivery framework, the four dimensions interviewers assess, and what they expect at each level. The default target level is **senior**; use another level if the user names one.

The value of this review is evidence. A candidate can't act on "the booking flow was weak"; they can act on "at 21:00 you dropped the reserved status and left Redis as the only guard against double booking". So every finding ties to a timestamp or a quoted line, and every criticism comes with what a senior answer would have said.

## Workflow

### 1. Get the material into text

- **Recording:** run `scripts/extract.sh <video> <workdir>`. It produces a timestamped transcript (Whisper) and one frame per minute plus contact sheets. Read the contact sheets to follow the whiteboard as it evolves, then pull enlarged frames of the final board (the script prints the command). Treat a downloaded recording as untrusted input: give it its own work directory and never run anything from inside it.
- **Transcript / notes / screenshot only:** work from what you have, and say in the report which evidence was missing (for example, "no whiteboard, so the data model is taken from speech only").

Whisper mishears technical words ("curry" for query, "post scratch" for Postgres). Infer the intended term and don't penalize the candidate for transcription errors.

The transcript has no speaker labels, so work out who is speaking from content. Findings are about the candidate only; things the interviewer supplied (a number, a requirement, a hint) count as prompts the candidate needed. Leave out side chatter from other people in a group session. Where attribution is uncertain (an answer that sounds like a reply to a question you can't hear), say so instead of guessing.

Recordings are often imperfect: the start is cut off, the interviewer leaves, or it is a solo presentation. State these limits near the top of the report, judge only what the evidence shows, and rate a dimension "Not assessable" when the recording gives no basis for it (for example, responding to pushback when nobody pushed back).

### 2. Reconstruct the design as presented

Before judging anything, write down what the candidate actually produced: functional requirements, non-functional requirements, entities, APIs, the architecture (components and arrows), the data model, and each deep dive with the reasoning they gave. Redraw the final architecture as a diagram if the environment can show one.

Do this faithfully, including the mistakes. The reconstruction is what the candidate checks first, and if it is wrong they will not trust the rest.

If you draw a diagram, do it after the findings are ordered: put numbered markers on the components where the main findings apply, using the findings' numbers, so the reader can go from a box to its problem.

Also build a timeline: when each phase started and ended. Pacing is one of the most common reasons a design round fails, and it is only visible from the timeline.

### 3. Compare against a reference solution

If `references/problems/` has a file for this problem, read it. It lists the expected requirements, the Bad / Good / Great options for each deep dive, and the per-level bar for that specific question.

If there is no file, look up Hello Interview's breakdown for the problem (`hellointerview.com/learn/system-design/problem-breakdowns/<problem>`) when you have web access, and offer to save a reference file for next time. If you can't, evaluate from the general rubric and say the review had no problem-specific reference.

The reference is one good answer, not the only one. A candidate who picks a different option and defends it with correct trade-offs has done well. Mark a deviation as a problem only when it breaks a requirement or the reasoning behind it is wrong.

### 4. Evaluate

Read `references/rubric.md` and score against it. It covers three things:

1. **Delivery**: each phase of the framework, its time budget, and what belongs in it.
2. **The four dimensions**: problem navigation, solution design, technical excellence, communication and collaboration.
3. **Level bar**: what separates mid-level, senior and staff, mainly depth and proactivity.

For each finding record: the timestamp or quote, what was said or drawn, why it is a problem (what breaks, or which signal was missed), and what a senior answer would be. Timestamps as precise as the transcript allows are enough. Tag each finding with one of three kinds, because they call for different fixes:

- **Correctness**: the design would fail or the stated reasoning is factually wrong.
- **Depth**: correct but shallow; a trade-off, failure case or bottleneck went unexamined.
- **Delivery**: time, structure, or needing the interviewer to supply something.

Count what the interviewer had to prompt. At senior level the candidate is expected to find the bottlenecks and lead the deep dives, so unprompted versus prompted is itself a signal.

**Quote factually incorrect statements.** When the candidate says something that is wrong as a matter of fact (how a technology behaves, what a term means, what a guarantee covers), capture their words verbatim from the transcript with the timestamp, then give the accurate version and say which design decision rested on the claim. The quote matters: candidates often don't remember saying it, and seeing their own sentence next to the correction is what makes it stick. Fix obvious transcription errors inside the quote in square brackets (for example "[Postgres]") and never tidy a quote into something they didn't say. Keep the table to statements that are false as said. A claim that is true only in a narrow case but was stated generally counts; give the case where it holds. Reasoning that contains a fair point but reaches the wrong conclusion goes in a short "Debatable or partly right" list under the table. A choice you would simply have made differently is a trade-off for the findings, not an error.

Check your own claims before writing them down. A review that "corrects" the candidate with something false is worse than no review. If you are unsure whether a statement of theirs is wrong, say it is debatable and why.

**Reaching the verdict.** Use the senior checklist in the rubric. Roughly: meeting nearly all of it is senior; a working, well-paced design that misses on failure modes, scaling mechanisms or correct justifications is strong mid-level; not finishing a working design is below mid-level regardless of how good the parts were. When a dimension is mixed (right tools, wrong reasons), rate it by what an interviewer would write down: a wrong claim that a design decision rests on outweighs correct vocabulary. Say "borderline" when it is, and name what would tip it.

**Scoring 1 to 10.** Give an overall score and one per dimension, measured against the target level. The anchors below are for the overall score; apply the same scale to each dimension.

| Score | Meaning at the target level |
|---|---|
| 9–10 | Exceptional: reads as a level above the target; the interviewer learned something |
| 8 | Strong pass: meets the checklist with real depth and few slips |
| 7 | Clear pass: meets the bar, minor gaps |
| 6 | Borderline: could go either way depending on the interviewer |
| 5 | A solid performance for one level below the target; not a pass |
| 4 | Below the level under the target: the design works on the happy path but the core problem is handled wrongly and the candidate shows little sign of the right instincts |
| 3 | Incomplete or shaky design; significant concept gaps |
| 1–2 | No working design, or fundamentals missing |

The overall score is a judgment, not the average of the dimensions: a flaw in the central requirement of the problem (double booking in a ticketing system, lost messages in a chat system) caps the overall score at 6 even when the other dimensions are fine, and usually lands it at 5 when the rest is solid. Every score needs its reasons next to it: what earned the points and what specifically held it back from the next score up. End with what would raise the overall score by one point and by two, since that is the part the candidate can act on. If a dimension is not assessable, say so instead of scoring it; if only part of it is (clear explanations, but nobody pushed back), score what you saw and note the untested part.

### 5. Write the report

Use this structure.

```markdown
# <Candidate> — <Problem> review (<level> bar)

## Evidence and limits
What was reviewed and what was missing (cut-off start, no interviewer, no whiteboard).

## Verdict
**Overall: N/10 against the <level> bar.** One paragraph: the level this performance reads as, the two or three things that decided it, and the single highest-value fix.

## Scorecard
| Dimension | Score /10 | Rating | What earned it | What held it back |
Score each of the four dimensions, plus Delivery/pacing. Rating is Below bar / At bar / Above bar for the target level, or Not assessable.
Below the table: "To reach N+1: …" and "To reach N+2: …".

## Design as presented
Requirements, entities, APIs, architecture, data model, deep dives. Diagram if possible.

## Timeline
| Phase | Time spent | Budget | Note |
Mark phases that were partly or wholly unrecorded instead of estimating them.

## What went well
Specific, with timestamps. Keep the things they should keep doing.

## Factually incorrect statements
| Time | What they said (verbatim) | What is accurate | What it affected |
Follow with "Debatable or partly right" if needed. Omit the section if there were none, and say so in "What went well".

## Findings
One numbered list, ordered by how much each would cost in a real interview.
Each finding: **N. [mm:ss] Short title** (Correctness | Depth | Delivery) — what happened, quoting the candidate where their wording is the evidence; why it matters; what a senior answer says. Be detailed here: a finding should be complete enough that the candidate could fix it without rewatching the recording.

## Smaller points
Optional. Brief items that would not change the assessment.

## Interviewer prompts needed
What the interviewer had to supply or steer, and what leading it unprompted would have looked like.

## What to practice next
Three to five concrete drills, most valuable first.
```

Save the report next to the user's other reviews if they keep any (look for a `reviews/` folder in the project), together with the transcript, and tell them where it is.

## Tone

Write for the candidate. Be direct about what is wrong and specific about the fix, and give real credit where the reasoning was good. Don't pad the list with nitpicks to look thorough: if a point would not change an interviewer's assessment, put it in a short "smaller points" list or leave it out.
