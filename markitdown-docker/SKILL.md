---
name: markitdown-docker
description: Convert files and URLs to Markdown with Microsoft's markitdown running inside a Docker container, so nothing gets installed on the host. Use this whenever the user wants the transcript of a YouTube video ("transcript", "trascrizione", "sottotitoli" of a youtube.com or youtu.be link), or wants to turn a PDF, Word, Excel, PowerPoint, HTML page, EPUB, image, audio file, CSV/JSON/XML, ZIP, Outlook .msg, Jupyter notebook, RSS feed, Wikipedia page or any http(s) URL into Markdown or plain text ("converti in markdown", "estrai il testo da"), or mentions markitdown at all, even when they do not mention Docker.
---

# markitdown in Docker

[markitdown](https://github.com/microsoft/markitdown) converts files and URLs to
Markdown. This skill runs it in a container built from `docker/Dockerfile`, so the
host needs only Docker. The image `markitdown-docker` provides three commands:

| Command | Use it for |
|---|---|
| `markitdown` | Local files. The real CLI, installed as `markitdown[all]`. |
| `yt-transcript` | YouTube videos. Names the file after the video title. |
| `markitdown-plus` | URLs, audio that is not in English, and anything that needs an LLM. |

It also carries ffmpeg and exiftool, which the audio and image converters need.

All three run the same way: `docker run --rm -v "<host folder>:<container path>"
markitdown-docker <command> ...`, with the host folders that hold the input and
receive the output mounted into the container. Create the output folder on the
host before mounting it. Below, `<skill folder>` is the folder that contains
this file.

## Step 1, every time: get the image ready

```powershell
& "<skill folder>\scripts\ensure.ps1"
```

It starts Docker Desktop if the engine is down, builds the image if it is missing
or if anything under `docker/` changed, and otherwise returns in about a second,
so there is no reason to skip it. The first build downloads about 1.5 GB and
takes several minutes: run that call with a 10 minute timeout. It ends with
`ready: markitdown-docker:latest`, or exits non-zero with the reason.

## YouTube transcript

```powershell
docker run --rm -v "C:\path\to\output-folder:/out" markitdown-docker yt-transcript "https://www.youtube.com/watch?v=VIDEO_ID"
```

The output file is named after the video title with spaces replaced by `-`:
"7 agent orchestration patterns backed by research" is saved as
`7-agent-orchestration-patterns-backed-by-research.md`. Do not pick a name
yourself and do not rename the result: the user asked for exactly this naming.
The command prints `title:`, `file:` (the bare file name), `languages asked:`
and `chars:`. Join the file name to the host output folder and report that full
path to the user.

- Any YouTube URL form works (watch, youtu.be, shorts, embed, live, with or
  without playlist parameters), and so does a bare video id.
- Put options after the URL.
- Without `--lang` the transcript is in the language spoken in the video:
  human captions in that language when there are any, otherwise YouTube's
  automatic ones. Leave `--lang` out unless the user asks for a specific
  language. Many videos also carry captions for YouTube's automatic dubs into
  other languages, which are not what the speaker said; the default skips them.
  When the spoken language cannot be established, `languages asked:` shows
  markitdown's default, English.
- `--lang it en` asks for those languages instead, in order of preference. A
  language the video has no captions for usually fails with exit code 3 and
  the list of languages that exist, because YouTube's caption translation is
  not reliably available.
- `--transcript-only` writes just the transcript text. By default the file also
  has the title, metadata and description, which is what the user normally wants.
- Characters Windows forbids in file names (`< > : " / \ | ? *`) are dropped
  from the title, since they cannot be kept.
- The transcript comes from the video's captions, as one block of text without
  timestamps. Exit code 3 means there was no transcript to save; the message
  says why (captions disabled, video unavailable, YouTube blocking the request,
  or the languages that do exist). Nothing is written in that case.
- If the user names no folder, use `youtube-transcript` in the current project.

## Convert a local file

Mount the folder that holds the file at `/work` (the container's working
directory) and use plain file names:

```powershell
docker run --rm -v "C:\path\to\folder:/work" markitdown-docker markitdown "report.pdf" -o "report.md"
```

- **Always write with `-o` into a mounted folder.** Markdown sent to stdout
  passes through PowerShell, which can mangle non-ASCII characters.
- **Input and output in different folders:** use two mounts, the input one
  read-only: `-v "C:\in:/in:ro" -v "C:\out:/out"`, then
  `markitdown "/in/report.pdf" -o "/out/report.md"`.
- **Many files:** `markitdown` takes one input per call, so loop inside a single
  container rather than starting one per file:

  ```powershell
  docker run --rm -v "C:\docs:/work" markitdown-docker sh -c 'for f in *.pdf; do markitdown "$f" -o "${f%.*}.md" || echo "FAILED $f"; done'
  ```

- Name the output after the input (`report.pdf` gives `report.md`) unless the
  user says otherwise, and tell them where it is.
- A quoted Windows path with spaces works as is in `-v`.

What markitdown reads: PDF, Word (.docx), PowerPoint (.pptx), Excel (.xlsx,
.xls), HTML, CSV, JSON, XML, plain text, EPUB, Jupyter notebooks (.ipynb),
Outlook messages (.msg), ZIP archives (every file inside is converted), images
(.jpg, .png: metadata, plus a description when an LLM is attached), audio
(.wav, .mp3, .m4a, .mp4: metadata plus speech transcription) and RSS/Atom feeds.

Audio is the one local format where plain `markitdown` is often the wrong
command: it assumes the speech is English and fails on anything else. For
other languages run `markitdown-plus` in its place, with the same mounts:

```powershell
docker run --rm -v "C:\path\to\folder:/work" markitdown-docker markitdown-plus "intervista.mp3" --audio-language it-IT -o "intervista.md"
```

The result is a few metadata lines, then `### Audio Transcript:` and the text.
Speech recognition gets words wrong, so tell the user the transcript is
unchecked. More in `references/advanced.md`.

## Convert a URL

```powershell
docker run --rm -v "C:\path\to\output-folder:/out" markitdown-docker markitdown-plus "https://en.wikipedia.org/wiki/Markdown" -o "/out/Markdown.md"
```

Use `markitdown-plus` rather than `markitdown` for URLs. Plain `markitdown`
fetches pages as "python-requests", which some sites refuse (Wikipedia answers
403); `markitdown-plus` runs the same conversion but identifies itself, so those
sites accept it. Wikipedia articles are reduced to the article body
automatically. For YouTube use `yt-transcript`, because of the file naming.

## Everything else

Read these only when the task needs them:

- `references/cli.md` — every `markitdown` flag: type and charset hints (`-x`,
  `-m`, `-c`), `--keep-data-uris`, plugins, the Azure options; and how to pipe
  standard input into the container.
- `references/advanced.md` — all `markitdown-plus` options, audio transcription
  and its language, image descriptions with an LLM, plugins such as
  `markitdown-ocr` (OCR for scanned PDFs), Azure Document Intelligence and
  Content Understanding, and upgrading or pinning markitdown.

## Before sending content out

Most conversions happen entirely inside the container. These three send the
content to an outside service. When the content is personal or confidential (a
recorded conversation, a contract, an identity document, medical or financial
papers), tell the user what would be sent and where, and wait for their
go-ahead. For anything else, just mention it in the report.

- Audio transcription sends the audio to Google's speech recognition service.
- `markitdown-plus --llm-model` sends images to the configured LLM endpoint.
- The Azure options send the whole document to the user's Azure resource.

For a local file that must not leave the machine, add `--network none` to
`docker run`: local conversions still work and nothing can be sent anywhere.

## When something fails

- `ensure.ps1` exits 3: Docker did not start in time. Ask the user to open
  Docker Desktop, then retry.
- `ensure.ps1` exits 4: the build failed. The last lines of the log are printed
  and the full log path is given.
- A URL fails with `403 Forbidden` under plain `markitdown`: use `markitdown-plus`.
- Accented characters come out wrong from a CSV or text file: the encoding was
  guessed wrong. Retry with `-c`, for example `-c cp1252` (see `references/cli.md`).
- A scanned PDF comes out empty: it has no text layer and needs OCR, see
  `references/advanced.md`.
- An audio file fails with `UnknownValueError`: no speech was recognized. Most
  often the speech is not English: retry with `markitdown-plus --audio-language`.
