---
name: parallel-work-lanes
description: Split a task into independent lanes (for example front end, back end and docs), give each lane to its own agent, and combine the results in the main thread. Use this whenever a task divides cleanly into parts that sit in different areas of the codebase or different folders and are independent of each other, even if the user did not ask for parallel work ("dividi il lavoro in corsie parallele", "lavora in parallelo sulle parti indipendenti", "un agente per il frontend e uno per il backend"). It does not suit work that has to be done in sequence, where too many agents can backfire. Here each agent does a different part of the job; for several agents attempting the same problem and keeping the best attempt, use best-of-n-attempts.
---

# Parallel work lanes

Split a task into lanes, parts that are independent of each other, and give
each lane to its own agent. Putting more agents on the same problem is not
always a good idea, but this is a case where it often is: when a project has
independent parts, each agent can solve one part separately and productivity
goes up.

## When to use it

Use it when the work can be split cleanly into different parts of the
codebase, for instance different folders. For example a front-end lane, a
back-end lane and a docs lane.

It does not suit a task that is more sequential. Think of building a house:
the base has to be built first, then the columns, then the roof. On work like
that, too many agents can backfire.

## How

1. Decide whether the work is cleanly separable into independent parts that
   sit in different areas of the codebase. If it is not, do not split it.
2. Have the main thread (the agent the user is talking to) split the work into
   those lanes and start one agent per lane.
3. Let each agent solve its own lane separately.
4. When the lanes are done, combine everything in the main thread.

## Watch for

- Sequence. Check for it before splitting: work that has to be done in order,
  like the house, is where too many agents can backfire.
- More agents on a problem are not always better. The clean separation into
  independent parts is the condition this pattern rests on.

## Related skills

- `best-of-n-attempts` — when the agents should all attempt the same problem
  and an automatic test picks the best attempt, instead of each doing a
  different part.
- `choosing-agent-orchestration-pattern` — when you are not sure whether the
  task should be split among agents at all.

## Source

- "7 agent orchestration patterns backed by research", YouTube talk
  (https://www.youtube.com/watch?v=IA6tr2Vq-3s); speaker not named in the
  transcript. Transcript:
  `youtube-transcript/7-agent-orchestration-patterns-backed-by-research.md`,
  pattern 2 at 2:32.
- Evidence: attributed to research ("this research said") that is not named;
  the talk's page of citations could not be read. The house and the front
  end, back end, docs split are the speaker's examples.
- Added: nothing.
