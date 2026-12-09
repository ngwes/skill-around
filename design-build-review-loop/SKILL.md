---
name: design-build-review-loop
description: Take a piece of work through three multi-agent stages in order (a council of models for the design, a builder with a separate verifier for the implementation, a team of specialized reviewers at the end) and go through it a couple of times if the reviewers find problems. Use this whenever a project or feature needs a design or architecture decision before coding, then building, then a thorough review, and it is to be done by agents from start to finish ("progetta, costruisci e fai revisionare con più agenti", "dal design alla review", "super team di agenti", "ciclo design build review"). A simple task needs only a single thread, and a medium one may need only builder-verifier-split.
---

# Design, build, review loop

Three orchestration patterns run in sequence: a council of models for the
design, a builder plus a separate verifier for the implementation, and a team
of specialized reviewers at the end. If the reviewers find problems, the work
goes through the loop again.

## When to use it

- The work has a design or architecture stage before the coding, is then
  built, and gets a review at the end.
- Each stage is backed on its own; the combination as a whole is not, so treat
  it as a workable default rather than a proven recipe.

A simple task needs only a single thread, and a medium-sized one is served by
a builder plus a verifier. Agents working together pay a coordination cost, so
weigh whether the work justifies three stages before starting.

## How

1. **Design with a council of models.** Before any code is written, have
   several models, ideally from different families, each propose a design or
   architecture. Have them vote on each other's proposals without knowing
   which model wrote which. Pick the best proposal or synthesize the strongest
   ones. The skill `council-of-models` has the details.
2. **Build with a builder and a verifier.** Build in the main thread (the
   agent the user is talking to), then have it start a subagent with fresh
   context to check the code and the output. The skill
   `builder-verifier-split` has the details.
3. **Review with a team of reviewers.** Start several reviewers, each looking
   at one aspect only (for example UX, code simplicity, edge cases, security).
   Each reports what could be improved in its aspect; combine the reports. The
   skill `specialized-reviewer-team` has the details.
4. **Loop.** If the reviewers find problems, fix them and go through the build
   and review stages again. Go through it a couple of times to make sure
   everything is solid.

## Watch for

- This runs three multi-agent patterns in a row, so it carries the
  coordination cost of all three.
- No number of rounds is given beyond "a couple".

## Related skills

- `council-of-models` — stage 1 in full; use it alone when only the design
  question is open.
- `builder-verifier-split` — stage 2 in full; use it alone for a medium-sized
  task.
- `specialized-reviewer-team` — stage 3 in full; use it alone when the work
  already exists and only needs reviewing.
- `choosing-agent-orchestration-pattern` — when you are not sure the task
  calls for the whole loop.

## Source

- "7 agent orchestration patterns backed by research", YouTube talk
  (https://www.youtube.com/watch?v=IA6tr2Vq-3s); speaker not named in the
  transcript. Transcript:
  `youtube-transcript/7-agent-orchestration-patterns-backed-by-research.md`,
  pattern 7 at 11:03.
- Evidence: in the speaker's words, each component is backed by research, "the
  whole thing not so much"; the speaker has found it solid in practice. A demo
  follows (a C++ physics, light and sound library: about a week, 6 billion
  tokens, 80,000 lines), though the transcript does not say it was built with
  exactly this loop.
- Added: that the problems found are fixed, and that the repeat covers
  building and reviewing rather than the design; the advice to weigh the
  coordination cost of three stages.
