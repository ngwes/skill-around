---
name: choosing-agent-orchestration-pattern
description: Decide whether a task needs more than one agent and, if it does, which orchestration pattern fits (single thread, builder plus verifier, parallel lanes, best of N, council of models, team of reviewers, a coordinator that relays instructions verbatim, or the full design-build-review loop). Use this before starting subagents or splitting work among agents whenever you have not yet settled on a setup, when a task looks hard enough to tempt you to add more agents, or when the user asks how to organise a team of agents ("quanti agenti servono", "come organizzo gli agenti", "quale pattern di orchestrazione uso", "conviene usare più agenti"). Start here when unsure; it points to the skill for each pattern.
---

# Choosing an agent orchestration pattern

A harder problem does not automatically call for more agents. Agents working
together pay a coordination tax. An old joke gives the idea, even if it is not
always accurate: a project that one developer finishes in a month takes two
developers two months. Too many managers and middle managers can be a problem,
and so can the type of problem: on a more sequential task, too many agents can
backfire. So do not add agents just because a problem is hard.

## How to choose

1. If the task is simple, use a single thread. No orchestration.
2. If the task is medium-sized, use a builder plus a separate verifier.
3. The other patterns are chosen by the shape of the task, not by its size.
   Each one listed under "Related skills" below suits a particular condition;
   use those whose condition holds.
4. Combine patterns where the project calls for it. They are guidelines, not
   strict rules, and can be matched and combined in whatever way works for the
   particular project.

"Simple" and "medium-sized" are judgment calls; no thresholds come with them.
Treat these steps as a place to start. They are not complete, and not exact.

## Watch for

- Building a team of agents with a leader, managers and assorted roles because
  it sounds right. Ask whether the structure is actually effective for this
  task before setting it up.
- Sequential work. When the parts have to be built in order, like a house that
  needs its base, then its columns, then its roof, too many agents can
  backfire.

## Related skills

- `builder-verifier-split` — a medium-sized task; one agent builds and a
  separate agent with fresh context verifies.
- `parallel-work-lanes` — the work divides cleanly into independent parts,
  such as front end, back end and docs.
- `best-of-n-attempts` — there are automatic tests or evals that can tell
  which of several parallel attempts solved the problem.
- `council-of-models` — the result has to be judged rather than tested, as
  with design and architecture before coding.
- `specialized-reviewer-team` — code or another output needs a review, with
  each reviewer covering one aspect.
- `verbatim-instruction-relay` — one agent coordinates several workers on the
  user's behalf and has to pass the user's instructions on.
- `design-build-review-loop` — the work runs from design through building to
  review, combining the council, the builder and verifier, and the reviewers.

## Source

- "7 agent orchestration patterns backed by research", YouTube talk
  (https://www.youtube.com/watch?v=IA6tr2Vq-3s); speaker not named in the
  transcript. Transcript:
  `youtube-transcript/7-agent-orchestration-patterns-backed-by-research.md`,
  the coordination tax at 0:56 and the decision chart at 8:42.
- Evidence: the coordination tax is the talk's general argument. The decision
  chart is the speaker's own aid, "a good place to start" that is "not
  complete".
- Not available: only the chart's first two branches are spoken (simple task,
  single thread; medium task, builder plus verifier). The rest was shown on
  screen and is not reconstructed here.
- Added: step 3 and the list under "Related skills", which pair each pattern
  with the condition stated in its own part of the talk. They are not the
  chart's missing branches.
