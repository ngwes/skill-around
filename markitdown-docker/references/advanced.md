# Advanced use

- [markitdown-plus](#markitdown-plus)
- [Audio transcription](#audio-transcription)
- [Image descriptions with an LLM](#image-descriptions-with-an-llm)
- [Plugins and OCR](#plugins-and-ocr)
- [Azure Document Intelligence](#azure-document-intelligence)
- [Azure Content Understanding](#azure-content-understanding)
- [Upgrading, pinning and removing](#upgrading-pinning-and-removing)

Secrets are passed with `-e NAME` and no value: Docker then copies the variable
from the host environment, so the secret never appears in the command line. If
the variable is not set on the host, ask the user to set it; do not ask them to
paste the key into the chat.

## markitdown-plus

A wrapper around markitdown's Python API for the options the CLI lacks:

```
markitdown-plus SOURCE [-o OUTPUT]
  --user-agent TEXT       User-Agent for URL fetches (a descriptive default is sent)
  --audio-language TAG    spoken language of an audio file, e.g. it-IT
  --llm-model NAME        attach an LLM; needs OPENAI_API_KEY in the container
  --llm-prompt TEXT       custom prompt for image descriptions
  --llm-base-url URL      endpoint of an OpenAI-compatible API
  -p, --use-plugins       enable installed plugins
  --keep-data-uris        keep base64 images in the output
```

SOURCE is a file path or URL, exactly as for `markitdown`. It has no type or
charset hints and no Azure options: use `markitdown` when those are needed.

## Audio transcription

markitdown transcribes .wav, .mp3, .m4a and .mp4 files by sending the audio to
Google's speech recognition service, so it needs network access and the audio
leaves the machine.

The `markitdown` CLI always assumes English. Speech in another language makes
it fail with `UnknownValueError` instead of producing text, so give the
language through `markitdown-plus`:

```powershell
docker run --rm -v "C:\folder:/work" markitdown-docker markitdown-plus "intervista.mp3" --audio-language it-IT -o "intervista.md"
```

The output is the file's metadata followed by `### Audio Transcript:` and the
text, without punctuation or timestamps. There is no text-only option: if the
user wants just the words, keep what follows that heading. Recognition is
imperfect (in testing, the same clip gave "prova di trascrizione" as .wav and
"prova vibrazioni" as .mp3), so present the transcript as unchecked, and prefer
the least compressed copy of a recording. Only short clips (a few seconds) were
tested; the free service behind it is intended for short audio, so a long
recording may fail, and if it does, say so rather than retrying.
`UnknownValueError` also appears when the file holds no recognizable speech
(music, silence).

## Image descriptions with an LLM

Without an LLM, an image file converts to its metadata only. With one,
markitdown adds a `# Description:` section for image files and describes the
pictures inside .pptx files.

```powershell
docker run --rm -e OPENAI_API_KEY -v "C:\folder:/work" markitdown-docker markitdown-plus "foto.jpg" --llm-model MODEL_NAME -o "foto.md"
```

- The client is OpenAI's library, so any OpenAI-compatible endpoint works: add
  `--llm-base-url https://host/v1` for a provider other than OpenAI. The key is
  always read from `OPENAI_API_KEY`.
- The model must accept images. Ask the user which model to use if they have
  not said; do not guess a model name.
- `--llm-prompt "..."` replaces the default "describe this image" prompt, for
  example to ask for the text in the image or for a description in Italian.

This path was not tested end to end when the skill was written (no API key was
available). The wrapper passes `llm_client`, `llm_model` and `llm_prompt` to
markitdown exactly as its documentation describes.

## Plugins and OCR

Plugins are extra pip packages. They must be inside the image, so install them
through `ensure.ps1`, which rebuilds the image and remembers the choice:

```powershell
& "<skill folder>\scripts\ensure.ps1" -ExtraPip "markitdown-ocr"   # add (space-separate several packages)
& "<skill folder>\scripts\ensure.ps1" -ExtraPip ""                  # remove them again
docker run --rm markitdown-docker markitdown --list-plugins         # what is installed
```

Installed plugins do nothing until enabled with `-p` (`markitdown` or
`markitdown-plus`).

**markitdown-ocr** reads the text in images embedded in PDF, Word, PowerPoint
and Excel files, including scanned PDFs, by sending those images to an LLM. It
therefore needs both `-p` and an LLM, which only `markitdown-plus` can attach:

```powershell
docker run --rm -e OPENAI_API_KEY -v "C:\folder:/work" markitdown-docker markitdown-plus "scansione.pdf" -p --llm-model MODEL_NAME -o "scansione.md"
```

With `-p` but no LLM the plugin still runs and extracts the normal text layer,
adding `## Page N` headings, but performs no OCR. Installing and enabling the
plugin was tested; OCR through a real LLM was not.

## Azure Document Intelligence

Sends the document to the user's Azure Document Intelligence resource instead
of converting offline, which helps with scanned documents and forms.

```powershell
docker run --rm -e AZURE_API_KEY -v "C:\folder:/work" markitdown-docker markitdown "fattura.pdf" -d -e "https://RESOURCE.cognitiveservices.azure.com/" -o "fattura.md"
```

- Authentication: markitdown uses the key in `AZURE_API_KEY` when it is set.
  Otherwise it falls back to Azure's default credential chain, which inside a
  container has no `az login` to find; a service principal can be supplied with
  `-e AZURE_TENANT_ID -e AZURE_CLIENT_ID -e AZURE_CLIENT_SECRET`.
- The endpoint can come from `-e MARKITDOWN_DOCINTEL_ENDPOINT` on `docker run`
  instead of the `-e URL` option of markitdown. Mind the two different `-e`:
  the one before the image name is Docker's, the one after is markitdown's.
- `--docintel-model-id prebuilt-invoice` (or another model) changes the model;
  `--docintel-features` and `--docintel-query-fields` enable add-ons, some of
  them billed extra. See `cli.md`.

Not tested when the skill was written (needs an Azure resource).

## Azure Content Understanding

The alternative Azure service, which also handles audio and video. It cannot be
combined with `-d`.

```powershell
docker run --rm -e AZURE_API_KEY -v "C:\folder:/work" markitdown-docker markitdown "video.mp4" --use-cu --cu-endpoint "<endpoint URL of the resource>" -o "video.md"
```

Authentication works as for Document Intelligence. `--cu-analyzer` picks an
analyzer (chosen by file type when omitted) and `--cu-file-types pdf,mp4` limits
which types are routed to the service. Not tested when the skill was written.

## Upgrading, pinning and removing

```powershell
& "<skill folder>\scripts\ensure.ps1" -Rebuild              # rebuild from scratch with the newest markitdown
& "<skill folder>\scripts\ensure.ps1" -Version "0.1.10"     # pin a version (remembered); -Version "" unpins
docker run --rm markitdown-docker markitdown --version      # what is installed
docker image rm markitdown-docker                           # free the disk space (about 1.5 GB)
```

A normal `ensure.ps1` call never upgrades markitdown on its own: the installed
version stays until `-Rebuild` or `-Version` is used. Editing anything under
`docker/` makes the next `ensure.ps1` rebuild automatically, which is quick
because the package layer is cached.
