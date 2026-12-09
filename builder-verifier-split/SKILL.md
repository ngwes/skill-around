---
name: builder-verifier-split
description: Have what one agent built checked by a separate agent that starts with fresh context, instead of asking the builder to check itself. Use this whenever you have built something (code and the output it produces) and the result needs verifying, on any task bigger than a simple one, even if the user did not ask for a second agent ("fai verificare da un altro agente", "controlla il lavoro con un subagente", "verifica con contesto pulito"). This is a single check by one verifier, a reasonable starting setup for a medium-sized task; for a deeper review by several reviewers that each cover one aspect, use specialized-reviewer-team.
---

# Builder and verifier split

One agent builds, and a different agent that starts with fresh context verifies
the result. You can ask the agent that built something to verify its own work,
but a separate verifier with fresh context performs better, much as human
developers check each other's code.

## When to use it

- You have built something and the result needs verifying.
- As a rough guide, and only a starting point: a simple task needs just a
  single thread, and a medium-sized task is where a builder plus a verifier
  fits.

For a simple task a single thread is enough. Agents working together pay a
coordination cost, and more agents are not always better.

## How

1. Build in the main thread (the agent the user is talking to) as usual.
2. When there is something to check, have the main thread start a subagent. It
   has to be a separate agent with fresh context, not the building
   conversation carried on: that separation is what makes the check better
   than the builder checking itself.
3. Ask the subagent to check both the code and the output the main thread
   produced. Tell it what the work was meant to achieve, so it has something
   to check against.
4. Take its findings back to the main thread and fix them.

## Related skills

- `specialized-reviewer-team` — when one general check is not enough and you
  want several reviewers, each looking at one aspect only.
- `design-build-review-loop` — when the build is one stage of a longer run
  that starts with a design stage and ends with a review stage.
- `choosing-agent-orchestration-pattern` — when you are not sure this is the
  right setup for the task.

## Source

- "7 agent orchestration patterns backed by research", YouTube talk
  (https://www.youtube.com/watch?v=IA6tr2Vq-3s); speaker not named in the
  transcript. Transcript:
  `youtube-transcript/7-agent-orchestration-patterns-backed-by-research.md`,
  pattern 1 at 1:44.
- Evidence: introduced as research-backed; the research is not named and the
  talk's page of citations could not be read. Placing it at medium-sized tasks
  comes from a chart the speaker calls incomplete and not fully accurate.
- Added: telling the verifier what the work was meant to achieve (step 3) and
  fixing what it finds (step 4).
