---
name: youtube-summary
description: Use when the user wants to know what a YouTube video says without watching it, from a youtube.com or youtu.be link or a transcript already saved from one ("riassumi questo video", "di cosa parla", "mi dici quello che viene detto in questo video", "summarize this video", "what are the takeaways", "TL;DR of this talk").
---

# YouTube summary

Summarize a YouTube video from its spoken content, in the chat. The summary
must be built from the transcript, not from the title, the description or what
you may already know about the video or its author.

## 1. Get the transcript

- If the user points at a transcript file, read that.
- Otherwise fetch it with the `markitdown-docker` skill (`yt-transcript`, saved
  in the project's `youtube-transcript` folder by default). Do not pass
  `--lang`: the default gets the captions in the language spoken in the video,
  and you write the summary in the user's language. A translated transcript
  loses what the speaker actually said. If the same video was fetched before, the fetch overwrites
  that file with a fresh copy; that is expected.
- If there is no transcript (exit code 3: captions disabled, video unavailable,
  YouTube blocking the request), say so and why, and stop. Do not summarize from
  the description or the title instead.
- Read the whole transcript before writing. Speakers qualify or reverse early
  claims later on.

## 2. Find out who is speaking

Get the channel's name from `author_name` in
`https://www.youtube.com/oembed?url=<video URL>&format=json` (in PowerShell:
`Invoke-RestMethod`). Use the speaker's name and role only as the transcript
states them ("I'm Nick", "I work in developer relations at Google"). A channel
name is not necessarily the speaker's name: use it as the speaker's name only
when the transcript agrees with it ("I'm Nick" on the channel "Nick Chapsas").
A name you only think you recognise is a guess, so leave it out. The same goes
for other people the speaker names: report them as the captions give them.

## 3. Write the summary in the chat

Reply in the language of the user's request, whatever the language of the
video. Do not write the summary to a file unless the user asks.

Fit the length to the request. When it asks for brevity ("quick summary",
"TL;DR", "in breve", "in due parole"), write a few lines and offer more. Any
other request gets a full summary, in this order:

1. **One opening line:** title, speaker or channel, length (from `Runtime`,
   e.g. `PT9M6S` is 9 minutes), and what the video is about.
2. **Context:** why the video exists, if the speaker says (a reply to an earlier
   video, a release, a problem).
3. **Main content:** the points, steps, features or arguments, in the order
   that makes them clearest. Keep the conditions and limits the speaker
   attached to them.
4. **The speaker's opinions**, kept apart from the content and attributed
   ("according to him", "secondo lui"). Claims about the world ("model X is
   better than 90% of developers", "this study proves Y") are the speaker's
   claims, not facts: report them as such and do not endorse or correct them
   unless the user asks.
5. **Links and resources** the speaker points to (repository, slides,
   citations), when the transcript or the description gives them. Leave out
   sponsor, affiliate and discount links.

End every summary, quick or full, with one or two short lines:

- the full path of the saved transcript;
- the mangled words that matter to the summary: names, products, technical
  terms the reader might look up. Infer the right word from context and what
  you know when you can, and give the corrected form in the summary. When you
  cannot, say you could not make it out rather than guessing. Do not list
  every caption slip.

## Common mistakes

| Mistake | Instead |
|---|---|
| Summarizing from the description when the transcript failed | Report that there is no transcript and stop |
| Writing in the video's language | Write in the language of the request |
| Presenting the speaker's opinions as facts | Attribute them to the speaker |
| A long write-up for "quick summary" | A few lines, then offer more |
| Naming a speaker you think you recognise | Only names from the transcript or oEmbed |

## Related skills

- `markitdown-docker`: fetches the transcript.
