---
name: best-of-n-attempts
description: Run several agents on the same problem in parallel, each exploring a different solution (for example in separate git worktrees), score the attempts with automatic tests or evals, and keep the winner. Use this whenever a problem has an automatic way to tell whether a solution works (deterministic tests, evals, candidates playing against each other) and one attempt may not get there, or when you would otherwise revert and retry over and over ("prova più soluzioni in parallelo", "tieni la soluzione migliore", "riprova finché passano i test"). Without automatic checks it is still effective, but less so; for a result that has to be judged rather than tested (a design, an architecture, a logo), see council-of-models.
---

# Best of N attempts

When an attempt at a problem does not work, a common move is to revert and try
again, and then again. Best of N is the same idea run in parallel: several
agents work on the same problem at the same time, each exploring a different
part of the solution space, and the winning attempt is kept.

## When to use it

Use it when there is an automatic way to tell whether a solution works. That
is where this pattern is particularly effective. Chess is a classic example:
you can find out automatically whether an algorithm is effective by having
candidates play against each other or against other engines.

Without automatic checks the pattern is still effective, but less so.

## How

1. Identify the automatic check: deterministic tests or evals that show
   whether an attempt solves the problem.
2. Have the main thread (the agent the user is talking to) start several
   workers on the same problem. No number is fixed for this pattern; choose N
   yourself. The workers can each get a separate space, for instance a
   separate git worktree, so that parallel attempts do not overwrite each
   other.
3. Let the workers explore different parts of the solution space, for example
   by pointing each one at a different approach.
4. Run the tests or evals on the attempts.
5. Keep the winning solution.

## Related skills

- `council-of-models` — when the result has to be judged rather than tested,
  as with a design, an architecture or a logo.
- `parallel-work-lanes` — when the agents should each do a different,
  independent part of the job instead of all attempting the same problem.
- `choosing-agent-orchestration-pattern` — when you are not sure which setup
  fits the task.

## Source

- "7 agent orchestration patterns backed by research", YouTube talk
  (https://www.youtube.com/watch?v=IA6tr2Vq-3s); speaker not named in the
  transcript. Transcript:
  `youtube-transcript/7-agent-orchestration-patterns-backed-by-research.md`,
  pattern 3 at 3:45.
- Evidence: one of five "building blocks" in a talk that presents its patterns
  as research-backed, but no study is mentioned for this one. Chess is the
  speaker's example.
- Added: the reason for separate workspaces, and pointing each worker at a
  different approach as the way to make attempts differ. The source gives no
  value for N.
