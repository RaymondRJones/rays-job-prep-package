# Rubric

Paraphrased from Hello Interview's "System Design in a Hurry" (delivery framework and introduction) and the "What is expected at each level?" sections of their problem breakdowns. Companies word their rubrics differently; this is one well-regarded source, not any company's official form.

## Contents
1. Delivery framework: phases, time budgets, what to check
2. The four assessment dimensions
3. Level bar: mid-level, senior, staff
4. Senior checklist

## 1. Delivery framework

The steps add up to roughly 35 minutes of a 45-minute round. The most common failure is not finishing a working system, which usually comes from spending time on the wrong things, not from working slowly.

| Phase | Budget | Good looks like | Common mistakes |
|---|---|---|---|
| Requirements | ~5 min | Top 3 functional requirements as "users should be able to…"; the rest explicitly out of scope. 3 to 5 non-functional requirements as "the system should…", tied to this system and quantified. | A long feature list. Generic NFRs ("low latency", "scalable") with no number or component. Interviewer has to supply the numbers. |
| Core entities | ~2 min | A short list of nouns, offered as a first draft. | Writing the full schema here. Poor names. |
| API | ~5 min | One endpoint per functional requirement, REST by default, plural resources, sensible return types. User identity from the auth token. | User ID in the body or path. Endpoints left unfinished. Listing every field. |
| Data flow (optional) | ~5 min | Only for pipeline-style systems. | Doing it when the system has no long sequence. |
| High-level design | 10–15 min | Walk the API endpoint by endpoint, adding only what each needs. Say how data flows and what state changes. Relevant columns next to the store. Note future complexity out loud and move on. | Adding caches, queues and shards before the basic flow works. Silent drawing. Documenting every column or type. |
| Deep dives | ~10 min | Go back through each NFR and harden the design: bottlenecks, edge cases, failure modes. Candidate leads, at senior level and above. | Reaching deep dives with minutes left. Waiting to be asked. Talking over the interviewer's probes. |

**NFR prompts worth checking** (not all apply to every problem): consistency versus availability, and whether that differs per path; environment constraints; scale and burstiness, read/write ratio; latency targets for specific operations; durability; security; fault tolerance; compliance.

**Capacity estimation:** only do the math when the result changes a design decision. Estimating storage and QPS just to conclude "it's a lot" wastes time. It is fine, and good, to say "I'll skip estimates up front and do the math when a decision needs it". The reverse failure also exists: making a sizing decision (sharding, a single node, a heap in memory) without the number that justifies it.

**Order of work:** satisfy the functional requirements first with a simple design, then use deep dives to meet the non-functional ones. A candidate who says "this is naive, I'll come back to it" and does come back is following the framework correctly.

## 2. The four assessment dimensions

### Problem navigation
Breaking an under-specified problem down, prioritizing what matters, and getting to a working solution. Often the most important dimension.

Failure signs:
- Requirements not explored; scope never agreed.
- Time spent on trivial parts while the hard part is untouched.
- Stuck on one piece.
- No working end-to-end system by the end.

### Solution design
How each piece is solved and how the pieces fit together.

Failure signs:
- Core concepts misunderstood (for example, what a transaction guarantees, what a lock protects).
- Scaling and performance ignored, or asserted without mechanism ("it autoscales").
- A design that is hard to follow, with responsibilities unclear.
- Answers that sound memorized and fall apart when probed. Interviewers test this by doubting a choice or asking for the trade-off.

### Technical excellence
Knowing current technologies and well-known patterns, and applying them correctly to this problem.

Failure signs:
- Not knowing the standard tool for the job.
- Outdated assumptions about what a single machine or a modern database can do.
- Naming a technology without being able to say how it works here (what the key is, what the TTL is, what happens on failure).
- Wrong factual claims about how a technology behaves.

### Communication and collaboration
Explaining clearly, responding to questions and feedback, working with the interviewer.

Failure signs:
- Explanations that are hard to follow, or a whiteboard nobody could reconstruct the next day.
- Defensive or dismissive when challenged.
- Lost in detail; ignoring or talking over the interviewer's steering.

## 3. Level bar

| | Mid-level | Senior | Staff+ |
|---|---|---|---|
| Breadth : depth | ~80 : 20 | ~60 : 40 | ~40 : 60 |
| Basics | Covered well; components can be surface-level but must be explainable | Moved through quickly to leave time for depth | Breezed through |
| Who drives deep dives | Interviewer, in the later stages | Candidate identifies the problems and leads | Candidate; interviewer only focuses the discussion |
| Trade-offs | Can explain when asked | States pros and cons of each choice and justifies it | Decisions informed by real-world operation and configuration |
| Proactivity | Not expected to spot issues precisely | Anticipates bottlenecks, failure modes and reliability risks | Raises issues the interviewer had not thought of |
| Depth target | Clear API and data model, working high-level design, one core problem solved adequately | Quality solutions to the main hard problems; some hints are acceptable | Deep in 2 to 3 areas, with solutions the interviewer might learn from |

## 4. Senior checklist

Use this to decide the verdict. A senior performance does most of these; missing several of the first five reads as mid-level.

1. **Finished a working design** that satisfies every core functional requirement.
2. **Got through the basics fast** enough to leave at least a third of the time for deep dives.
3. **Quantified the non-functional requirements** without being handed the numbers.
4. **Led the deep dives**: named the bottlenecks and risks before being asked.
5. **Justified each major choice with trade-offs**, including the options rejected and why. Rejections must be for correct reasons.
6. **Examined failure modes** of the chosen components: what happens when the cache, lock service, queue or database node is down or slow, and what still guarantees correctness.
7. **Discussed scaling with mechanisms**: replication, partitioning or sharding key, caching strategy and invalidation, not just "add more servers".
8. **Explained how each technology is used here**: the keys, TTLs, indexes and sync path, not only its name.
9. **Stated correct facts.** One or two slips are normal; a wrong claim used to justify a design choice is a real mark against technical excellence.
10. **Collaborated**: checked in at phase boundaries, took probes and hints well, kept the board readable.
