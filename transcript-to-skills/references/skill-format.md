# Format of a created skill

## Folder

```
<skills folder>/
└── skill-name/
    └── SKILL.md
```

One folder per skill, holding `SKILL.md`. Add a `references/` file only when the
source supplies bulky material (a long checklist, a table) that most uses of the
skill will not need.

## Name

- Lowercase letters, digits and hyphens, at most 64 characters, and identical
  to the folder name.
- Name the action or the situation, not the source: `builder-verifier-split`,
  not `talk-pattern-1` or `smith-keynote-tips`.
- If the folder already exists: when it came from the same source, update it;
  otherwise do not overwrite it. Extend it if it serves the same situation, or
  choose a more specific name.

## Frontmatter

```
---
name: skill-name
description: What the skill makes the agent do, then when to use it.
---
```

Use only these two keys. Keep the description on one line, at most 1024 characters,
without `<` or `>`. Because it is YAML, do not put a colon followed by a space
or a space followed by `#` inside it, unless the whole value is wrapped in
double quotes.

## Description

The description is all an agent sees when deciding whether to load the skill,
so everything about when to use it goes here and not in the body.

- Say what the skill does, then the situations that call for it, including the
  words a user would actually use.
- Lean towards triggering: agents skip skills more often than they overuse
  them. "Use this whenever ..., even if the user does not ask for it by name."
- Make siblings distinguishable. If two skills from the same source could both
  seem to fit, say in each what sets it apart.

Weak: `How to review code with several reviewers.`

Better: `Review code or any other output with several reviewers that each look
at one aspect only (security, edge cases, simplicity, UX). Use this whenever a
review matters enough to want more than one pass, or the user asks for a
thorough or multi-angle review, even if they do not mention separate reviewers.`

## Body

Use the sections the content needs; this order works for most skills:

```markdown
# Title

One paragraph: what this is and the principle that makes it work.

## When to use it
The situations it fits, and the ones where it does harm or is not worth its cost.

## How
1. Numbered steps the agent carries out.

## Watch for
Pitfalls and limits the source names.

## Related skills
- `sibling-skill-name` — when to use that one instead, or next.

## Source
- Title, author and link, and the transcript file (path relative to the
  project root, with the timestamp or chapter if any). The author is whoever
  the transcript or the video's own metadata names; never a guessed name.
- Evidence: how the source supports this (a study it cites, the speaker's own
  experience, an untested idea), in a sentence or two.
- Not available: material the skill would have needed and could not get (a
  chart shown on screen, an unreadable link). Leave the line out if none.
- Added: substance in this skill that is not in the source (a step, a number, a
  reason). Write "nothing" if so.
```

`## Source` is required: it tells a reader how far to trust the skill and lets
anyone trace it back. Keep it short, about ten lines at most. It is loaded
every time the skill is used, and it is a pointer to the transcript, not a
second copy of it: quote only where the exact wording matters. When neither
the transcript nor the video's metadata gives the author or the link, say so
in three words and move on.

In `## Related skills`, put skill names in backticks; each must be a folder in
the skills folder. A chooser skill lists its options there, one line each with
the condition that selects it, and its "How" section points to that list.

## Style

- Imperative: "Start a second agent", not "a second agent can be started".
- Explain why a step exists instead of shouting it. A wall of capitalised MUSTs
  is a sign the reason is missing.
- Use an example from the source where it makes a step concrete.
- No "the speaker", "the video", "the talk" or "as mentioned" outside the
  Source section: the reader has not seen the source.
- Cut anything that does not change what the agent does.
