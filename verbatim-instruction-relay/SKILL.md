---
name: verbatim-instruction-relay
description: When you coordinate other agents on a user's behalf, pass the user's instructions to the worker word for word, as a quotation, instead of paraphrasing them. Use this whenever you are the coordinator, manager or main thread that hands a user's request to a subagent or worker, or when you set up one agent to manage several others, even if nobody asks for it ("fai da coordinatore", "passa le mie istruzioni ai subagenti", "riferisci esattamente quello che ho detto", "un agente che coordina gli altri"). It is a rule for the hand-off itself, so it applies alongside any other orchestration pattern. It counters the middle-manager problem, where the coordinator may not pass on exactly what the user meant.
---

# Verbatim instruction relay

A coordinating agent that receives a request and gives it to a worker may not
represent exactly what the user said or was trying to solve. This is the
middle-manager problem. The remedy is simple: pass the user's instruction on
verbatim. A quotation loses less context than a paraphrase.

## When to use it

- You are the coordinator: the agent the user talks to, which hands work to
  other agents (workers, subagents, other threads).
- You are setting up one agent to coordinate several threads for a user. This
  is the kind of setup someone wants when they run many threads at once,
  forget which thread is about which topic, or send a message to the wrong
  one.

## How

1. When the user gives you an instruction that a worker will carry out, give
   the worker the user's exact words as a quotation attributed to the user,
   for example "[user's name] said this exact thing" followed by the words.
2. If the request came with attachments such as voice messages, quote what the
   user said in them as well.
3. When the user gives several instructions meant for different workers, give
   each worker the instruction meant for it, verbatim.
4. Do not replace the quotation with your own summary of what the user wants:
   a paraphrase loses more context than the quotation does.

## Watch for

- Quoting loses less context; it does not remove every cost of having a
  coordinator. A coordinator is a layer of management, and too many managers
  and middle managers can be a problem in a team of agents.

## Related skills

- `choosing-agent-orchestration-pattern` — when you are deciding whether the
  task needs a coordinator and workers at all.

## Source

- "7 agent orchestration patterns backed by research", YouTube talk
  (https://www.youtube.com/watch?v=IA6tr2Vq-3s); speaker not named in the
  transcript. Transcript:
  `youtube-transcript/7-agent-orchestration-patterns-backed-by-research.md`,
  the coordinator problem at 9:20 and pattern 6 at 10:15.
- Evidence: the speaker's own setup and experience, presented after the five
  research-backed "building blocks"; no study is mentioned for it.
- Added: nothing.
