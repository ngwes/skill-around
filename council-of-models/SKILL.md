---
name: council-of-models
description: Get proposals from several models, ideally from different model families or companies, have them vote on each other's proposals without knowing which model wrote which, then pick the best one or synthesize the strongest. Use this whenever a result has to be judged rather than tested, as with a design, an architecture or a logo, and especially at the design and architecture stage before any code is written ("fai proporre il design a più modelli", "consiglio di modelli", "fai votare i modelli", "confronta le proposte di più modelli"). When an automatic test or eval can score the candidates, see best-of-n-attempts.
---

# Council of models

Several models each come up with their own proposal, then vote on each other's
proposals without being told which model wrote which. Models from different
families, even different companies, complement each other's blind spots, and
a council typically comes up with strong solutions.

## When to use it

- There is no automatic way to tell whether the result is good, so it takes
  judgment: a logo, a design, an architecture.
- The stage before coding: design and architecture.

## How

1. Ask several models to each produce a proposal for the same thing: a design,
   an architecture, a solution. Three proposers is one workable number. Take
   them from different families, different companies even, if you can,
   because that difference is where the benefit comes from.
2. Collect the proposals and present them for voting without saying which
   model produced which, so that each vote goes to the proposal and not to
   its author.
3. Have several judges vote on the proposals. The proposing models can be the
   judges, voting on each other's ideas.
4. Count the votes, then either pick the best proposal or synthesize the
   strongest ones into one.
5. If the result is still not satisfying, have the models iterate on it for
   another round.

Example of rounds: a logo. One model drew the first version and the person who
asked for it did not quite like it. Three models then iterated on it, a second
round followed, and that person found the final version much better than the
first.

## Watch for

- Different families are the ideal, not a requirement. But the benefit of this
  pattern, complementing each other's blind spots, depends on the models being
  different from each other.

## Related skills

- `best-of-n-attempts` — when an automatic test or eval can score the
  candidates, so no vote is needed.
- `design-build-review-loop` — when the council is the design stage of a
  longer run that goes on to building and reviewing.
- `choosing-agent-orchestration-pattern` — when you are not sure which setup
  fits the task.

## Source

- "7 agent orchestration patterns backed by research", YouTube talk
  (https://www.youtube.com/watch?v=IA6tr2Vq-3s); speaker not named in the
  transcript. Transcript:
  `youtube-transcript/7-agent-orchestration-patterns-backed-by-research.md`,
  pattern 4 at 5:06.
- Evidence: the speaker's personal experience ("works pretty well in my
  experience"), with the logo as the example. Later called research-backed as
  part of the combined loop, without naming a study.
- Added: the reason for hiding authorship; that the orchestrating agent
  collects the proposals and counts the votes; step 5, which generalises the
  logo anecdote. "Three" is the example's number, not a rule. The model names
  in the transcript are garbled and were left out.
