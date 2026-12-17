---
name: transcript-to-skills
description: Turn a transcript (a talk, tutorial, course lesson, podcast, interview, meeting or any recorded explanation) into as many agent skills as it really contains, each written to its own folder in the skills folder. Use this whenever the user asks to make, extract, derive or pull skills out of a transcript, a video, a talk or a recording ("tira fuori le skill da questo transcript", "che skill verrebbero fuori", "crea una skill da questo video"), even if they only point at a transcript file or a video link and say "make skills from this".
---

# Transcript to skills

A transcript is a person explaining what they know. A skill is a set of
instructions that lets an agent do something it would otherwise do worse. The
work here is the translation between the two: find what in the transcript is
actionable, decide how many skills that makes, and write each one so that it
works for an agent who will never see the transcript.

The number of skills is a result, not a target. One transcript may hold a dozen
skills, one, or none.

## 1. Read the whole source

- Read the transcript from start to finish before deciding anything. Speakers
  qualify, narrow or reverse their early claims later on, and the conditions
  under which a technique fails often come in a passing remark.
- If the user gave a video link and no transcript, get the transcript first
  (the `markitdown-docker` skill does this, if it is available).
- A transcript is speech run through recognition software: no punctuation,
  filler words, and mis-heard names and technical terms. Work out the meaning
  from context ("console of models" in a talk about voting is "council of
  models"). When a term cannot be resolved, leave it out of the skills and list
  it in the report; a confident wrong guess is worse than a gap.
- The transcript often points outside itself: a description with links to
  slides, a repository, citations, prompts, or "as you can see in this chart".
  That material is part of what is being taught. Fetch it when you can and note
  which statements came from it. When you cannot, record the gap. Do not
  reconstruct a chart or a prompt nobody showed you.
- Find out who made it, because every skill credits its author. Use the name
  the transcript or its metadata gives. For a YouTube video whose transcript
  does not say, ask YouTube: `https://www.youtube.com/oembed?url=<video
  URL>&format=json` returns the title, `author_name` (the channel) and
  `author_url`. Credit what a source actually states and nothing more: a
  channel name is not necessarily the speaker's name, and a name you only
  believe you recognise is a guess.
- For a long transcript, build the inventory section by section, then merge.

## 2. Inventory what it teaches

List every teachable unit: a technique, a procedure, a decision rule, a
checklist, a heuristic, a pitfall together with its remedy. For each, note:

- what an agent would do with it,
- the situation that calls for it,
- the conditions, limits and evidence the speaker attached to it,
- where in the transcript it is.

Leave out what cannot be turned into instructions: biography, jokes, promotion,
news, opinions with no consequence for action, things that are named but not
explained. Demonstrations and results are evidence, not instructions; they can
supply an example or a reason inside a skill, but they are not skills.

The subject does not have to be something an agent does alone. A talk on
negotiating a salary yields a skill for helping a user prepare a negotiation
with that method.

## 3. Decide how many skills

The right number is the number of distinct situations in which an agent would
want to reach for something from this transcript. Each skill is loaded on its
own, when its situation comes up, so the split follows the situations, not the
speaker's outline.

A unit gets its own skill when all three hold:

1. **It has its own trigger.** You can write "use this when ..." in a way that
   does not equally describe a sibling.
2. **It stands alone.** An agent holding only this skill can act on it.
3. **The source gives it substance.** You can say when, how and what to watch
   for from what the source says, not from what you would add.

Then adjust:

- **Merge** units that are always used at the same moment, or where one is just
  a step of the other. A single tip with no trigger of its own goes into the
  skill whose situation it shares, or is dropped.
- **Split** a topic that hides several triggers. "Seven patterns for X" is
  usually seven skills when each pattern suits different circumstances: an
  agent facing one of them should not have to load the other six.
- **Add a chooser** when the source teaches how to choose among the units (a
  decision rule, a comparison, a flowchart). The chooser holds the choice logic
  and one line per option, and names the sibling skills instead of repeating
  them. When only part of the choice logic is available (a chart shown on
  screen, of which two branches are spoken), use the part you have plus the
  condition the source states for each unit, and say what is missing. Do not
  fill in the rest.
- **A combination is its own skill** when the source presents it as a workflow
  with its own occasion. It names the skills it combines, and still says enough
  to be followed alone.
- **Reuse** what exists: look in the skills folder (step 4) first. If a skill for the
  same situation is already there, extend it and add this source to it rather
  than creating a near-duplicate.

Do not pad. A transcript with one idea gives one skill. A transcript with
nothing actionable gives none, and saying so is the correct outcome.

Go on to writing without waiting for approval, unless the user asked to see the
split first; the report at the end shows it either way.

## 4. Write each skill

Each skill goes in `<skills folder>/<skill-name>/SKILL.md`. The skills folder
is, in this order: the folder the user names for this request; the folder the
project's CLAUDE.md names for transcript-to-skills; otherwise `created-skills`
in the project root, created if missing. Read `references/skill-format.md` before writing the first
one: it has the required frontmatter, the body layout and the naming rules.

What makes these skills good:

- **Write for an agent in the middle of a task who never saw the source.** Give
  the instruction directly. "The speaker says" and "in the video" belong only
  in the Source section.
- **Turn "what they did" into "what you do".** A speaker describes; a skill
  directs. Spell out the steps with the means an agent has, and keep them
  general where the source is general ("start a subagent" rather than one
  product's command) unless the source is about a specific tool.
- **Keep the conditions.** When it works, when it backfires and what it costs
  are what stop an agent from applying a technique where it does harm. They
  carry as much weight as the steps.
- **Give the reason.** An agent that knows why a step exists can handle the
  case the skill did not foresee.
- **Stay faithful.** Every instruction must trace back to the source. Where a
  skill needs something the source does not give to be executable (a step, a
  default number, a reason, the wording of a prompt), add the minimum and list
  it under "Added" in the Source section, so a reader can tell teaching from
  filling-in. "Added" is for substance like that. What this skill itself asks
  for (trigger phrases, pointers to sibling skills, section headings) is
  packaging and is not listed.
- **Carry the speaker's own confidence, no more.** "Backed by a study", "in my
  experience" and "I have not validated this" are different claims; keep them
  different. Do not name a study, a person or a number the source did not name.
  State the confidence once, in the Source section, and write the steps
  plainly: a body that repeats "pretty good" and "in a lot of situations"
  after every sentence is faithful to the speaker's phrasing and useless to
  the reader.
- **A description is a trigger, not a claim.** "Use this whenever the work
  divides into independent parts" tells an agent when to consider the skill;
  the conditions and limits live in the body. Write descriptions to trigger.
- **Let size follow substance.** A skill that is one rule and its reason can be
  fifteen lines.
- **Connect the siblings.** Where one skill hands off to another, name it.
- **Language:** write in the language of the speech (an auto-translated title
  or description does not count) unless the user asks for another. If the user
  writes in a different language, add a few trigger phrases in their language
  to each description.

### List them in the README

The skills folder's `README.md` has a table with one row per skill. Add a row for
each skill you create, and update the row of a skill you extend:

```markdown
| Skill | What it is for | Derived from |
|---|---|---|
| [skill-name](skill-name/SKILL.md) | One short phrase | ["Title of the source"](link) by [Author](author link) |
```

If the README has no table yet, add one under a `## Skills` heading. Leave
everything else in the README as it is. When the author could not be
established, write the title and link alone rather than a guessed name.

## 5. Check the result against the transcript

Writing introduces drift, so check before reporting. For each skill, with the
transcript beside it:

- Is every instruction traceable to the source or listed under "Added"?
- Did a condition or caveat get lost, or a claim get stronger than it was?
- Read it as someone who never saw the transcript: any undefined term, any
  "as mentioned", any step that assumes the rest of the talk?
- Across the set: can you tell from the descriptions alone which skill to pick
  in a given situation? Overlapping descriptions mean the split or the wording
  is wrong.
- Did a garbled word from the transcript leak in?

If you can start a subagent, give it this check, with the transcript and the
skills but without your notes: it reads what you wrote rather than what you
meant. Ask it for what is wrong, missing or overstated, not for a citation
behind every sentence. Fix what it finds in one pass; a second round is not
needed. Where a finding contradicts this skill (it objects to trigger phrases
or sibling pointers as "not in the source"), this skill wins.

Then run the structural check, which catches broken frontmatter, a name that
does not match its folder, a missing Source section, references to skills
that do not exist and skills missing from the README table:

```powershell
& "<skill folder>\scripts\check.ps1" -Path "<skills folder>" -Only <skill-a>,<skill-b>
```

`<skill folder>` is the folder that contains this file. List after `-Only`
every skill you created or extended in this run. The skills folder can also hold
skills that were not made from a transcript and do not follow this format, so
do not check the whole folder. Fix every `FAIL`; read each `warn` and fix it
unless it is a false alarm.

## 6. Report

Tell the user, briefly:

- the skills created: name, and the situation each one is for;
- what was left out of the transcript and why;
- the gaps: unresolved terms, links that could not be read, anything listed
  under "Added";
- that skills in the skills folder are not loaded automatically. To use one,
  copy its folder into `.claude/skills/` (this project) or `~/.claude/skills/`
  (every project).
