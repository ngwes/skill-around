---
name: specialized-reviewer-team
description: Review code or any other output with a team of reviewers that each look at one aspect only (for example UX, code simplicity, edge cases, security), then combine their reports. Use this whenever a review should catch more mistakes than one general pass, such as the final review of a larger build, or when the user asks for a thorough or multi-angle review, even if they do not mention separate reviewers ("fai una review approfondita", "revisione da più punti di vista", "team di revisori", "controlla sicurezza e casi limite"). This is several reviewers with one focus each; for a single fresh-context check of what was just built, use builder-verifier-split.
---

# Team of specialized reviewers

Give a review to a team of reviewers, each focused on a different aspect of
the code or output. Reviewers find more mistakes when each is asked to
specialize in one particular area. This was found for human code reviewers,
and the same kind of result has been found for AI judges.

## When to use it

- You want to review code or another output and catch more of its mistakes.
- At the end of a build, after the building and verifying.

Like any setup with several agents it has a coordination cost, and a simple
task needs only a single thread.

## How

1. Choose the aspects to review. One set is UX, code simplicity, edge cases
   and security. These are not necessarily the best areas for every case:
   choose the ones that matter for the particular application and the thing
   being built.
2. Have the main thread (the agent the user is talking to) start one reviewer
   per aspect: four, with the set above. Each reviewer looks at its own
   aspect only.
3. Have each reviewer write a report on what could be improved in that aspect.
4. Combine the reports at the end.
5. Hand the combined reports to the user to review, or have the main thread
   review them.

## Watch for

- The choice of aspects. A set that suits one application is not necessarily
  the best for another.
- The gain comes from each reviewer specializing in one area, so keep every
  reviewer to its own aspect.

## Related skills

- `builder-verifier-split` — when a single fresh-context check of the work is
  enough.
- `design-build-review-loop` — when this review is the last stage of a run
  that is gone through again if the reviewers find problems.
- `choosing-agent-orchestration-pattern` — when you are not sure which setup
  fits the task.

## Source

- "7 agent orchestration patterns backed by research", YouTube talk
  (https://www.youtube.com/watch?v=IA6tr2Vq-3s); speaker not named in the
  transcript. Transcript:
  `youtube-transcript/7-agent-orchestration-patterns-backed-by-research.md`,
  pattern 5 at 6:57.
- Evidence: two studies the speaker cites without naming them: one from 1995
  on human code reviewers, and a newer one finding the same kind of result
  for AI judges. The talk's page of citations could not be read.
- Added: the note on coordination cost, taken from the talk's general point
  rather than from this pattern's passage.
