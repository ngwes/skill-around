# markitdown command line reference

`markitdown [FILENAME]` — FILENAME is a file path or a URL. Without FILENAME it
reads standard input. Exit code 1 on error, with a Python traceback whose last
line names the cause.

Inside the container the general shape is:

```powershell
docker run --rm -v "C:\folder:/work" markitdown-docker markitdown [options] "input.ext" -o "output.md"
```

This table matches markitdown 0.1.10. To see the help of the installed version:
`docker run --rm markitdown-docker markitdown --help`

## Options

| Option | What it does |
|---|---|
| `-o`, `--output FILE` | Write to FILE instead of stdout. |
| `-x`, `--extension EXT` | File-extension hint, e.g. `-x pdf`. Mainly for standard input. |
| `-m`, `--mime-type TYPE` | MIME-type hint, e.g. `-m application/pdf`. |
| `-c`, `--charset NAME` | Charset hint for text input, e.g. `-c utf-8` or `-c cp1252`. |
| `--keep-data-uris` | Keep base64 `data:` images in the output. By default they are truncated. |
| `-p`, `--use-plugins` | Convert with the third-party plugins installed in the image. |
| `--list-plugins` | List the installed plugins and exit. |
| `-d`, `--use-docintel` | Convert through Azure Document Intelligence instead of offline. Needs an endpoint. Cannot be combined with `--use-cu`. |
| `-e`, `--endpoint URL` | Document Intelligence endpoint. Defaults to the `MARKITDOWN_DOCINTEL_ENDPOINT` environment variable. |
| `--docintel-model-id ID` | Model, e.g. `prebuilt-layout` (the default), `prebuilt-invoice`, or a custom model id. |
| `--docintel-query-fields A,B` | Comma-separated field names to extract with the billable queryFields add-on (OCR file types only). |
| `--docintel-features A,B` | Comma-separated analysis add-ons for OCR file types: `barcodes`, `formulas`, `keyValuePairs`, `languages`, `ocrHighResolution`, `styleFont`. `formulas`, `ocrHighResolution` and `styleFont` cost extra. None is on by default; `none` requests none explicitly. |
| `--use-cu`, `--use-content-understanding` | Convert through Azure Content Understanding. Needs `--cu-endpoint`. |
| `--cu-endpoint URL` | Content Understanding endpoint. Defaults to the `MARKITDOWN_CU_ENDPOINT` environment variable. |
| `--cu-analyzer ID` | Analyzer id. Chosen by file type when omitted. |
| `--cu-file-types A,B` | Comma-separated file types to route to Content Understanding, e.g. `pdf,jpeg,mp4`. All supported types when omitted. |
| `-v`, `--version` | Print the version and exit. |
| `-h`, `--help` | Print the help and exit. |

The Azure options are explained in `advanced.md`.

There is no flag for the YouTube transcript language, for the User-Agent, or for
attaching an LLM. Those live in the `yt-transcript` and `markitdown-plus`
helpers (run either with `--help`).

## Type and charset hints

markitdown looks at the content as well as the extension, so a file with a
missing or wrong extension usually converts without help. Hints matter in two
cases:

- **Standard input**, where there is no file name at all: pass `-x` or `-m`.
- **Text in a legacy encoding.** A Windows-1252 CSV converted without a hint came
  out with wrong accented letters; with `-c cp1252` it was correct:

  ```powershell
  docker run --rm -v "C:\folder:/work" markitdown-docker markitdown "export.csv" -c cp1252 -o "export.md"
  ```

## Standard input

Mounting the folder is simpler and is the default choice. Piping is for content
that is not a file on disk. Add `-i` to `docker run` and give a type hint.

Text from PowerShell:

```powershell
$html | docker run --rm -i -v "C:\out:/out" markitdown-docker markitdown -x html -o "/out/page.md"
```

Binary content must not go through a PowerShell pipeline, which can treat it as
text and corrupt it. Let `cmd` do the redirection:

```powershell
cmd /c 'docker run --rm -i -v "C:\out:/out" markitdown-docker markitdown -x pdf -o /out/doc.md < "C:\in\doc.pdf"'
```
