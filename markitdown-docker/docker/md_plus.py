#!/usr/bin/env python3
"""markitdown-plus: markitdown with the options only its Python API has.

The markitdown command line cannot do three things this wrapper adds:

* Identify itself when fetching a URL. markitdown fetches as "python-requests",
  which some sites (Wikipedia among them) answer with 403. This sends a
  descriptive User-Agent instead.
* Transcribe audio in a language other than English.
* Attach an LLM, needed for descriptions of image files and of pictures inside
  PowerPoint decks, and for LLM-backed plugins such as markitdown-ocr. Any
  OpenAI-compatible endpoint works; the key is read from OPENAI_API_KEY, which
  is passed in with `docker run -e OPENAI_API_KEY`.

For everything else the plain `markitdown` command is the better choice.
"""
from __future__ import annotations

import argparse
import os
import sys
from importlib.metadata import version
from pathlib import Path

_ACCEPT = "text/markdown, text/html;q=0.9, text/plain;q=0.8, */*;q=0.1"  # what markitdown itself sends


def main() -> int:
    default_agent = f"markitdown-docker/1.0 (markitdown {version('markitdown')}; document conversion)"
    parser = argparse.ArgumentParser(
        prog="markitdown-plus",
        description="Convert a file or URL to Markdown using options the markitdown CLI lacks.",
    )
    parser.add_argument("source", help="file path or URL")
    parser.add_argument("-o", "--output", help="output file (default: stdout)")
    parser.add_argument(
        "--user-agent", default=default_agent,
        help=f'User-Agent for URL fetches (default: "{default_agent}")',
    )
    parser.add_argument(
        "--llm-model", default=os.environ.get("MARKITDOWN_LLM_MODEL"),
        help="attach an LLM with this model name (or set MARKITDOWN_LLM_MODEL); needs OPENAI_API_KEY",
    )
    parser.add_argument("--llm-prompt", help="custom prompt for image descriptions")
    parser.add_argument(
        "--llm-base-url", default=os.environ.get("OPENAI_BASE_URL"),
        help="endpoint of an OpenAI-compatible API (or set OPENAI_BASE_URL)",
    )
    parser.add_argument(
        "--audio-language", metavar="TAG",
        help="spoken language of an audio file, e.g. it-IT (markitdown assumes en-US)",
    )
    parser.add_argument("-p", "--use-plugins", action="store_true", help="enable installed plugins")
    parser.add_argument("--keep-data-uris", action="store_true", help="keep base64 images in the output")
    args = parser.parse_args()

    import requests
    from markitdown import MarkItDown

    session = requests.Session()
    session.headers.update({"User-Agent": args.user_agent, "Accept": _ACCEPT})
    options = {"enable_plugins": args.use_plugins, "requests_session": session}

    if args.llm_model:
        if not os.environ.get("OPENAI_API_KEY"):
            print(
                "markitdown-plus: OPENAI_API_KEY is not set in the container. "
                "Set it on the host and add `-e OPENAI_API_KEY` to docker run.",
                file=sys.stderr,
            )
            return 2
        from openai import OpenAI

        options["llm_client"] = OpenAI(base_url=args.llm_base_url) if args.llm_base_url else OpenAI()
        options["llm_model"] = args.llm_model
        if args.llm_prompt:
            options["llm_prompt"] = args.llm_prompt
    elif args.llm_prompt or args.llm_base_url:
        print("markitdown-plus: --llm-prompt and --llm-base-url need --llm-model.", file=sys.stderr)
        return 2

    convert_options = {"keep_data_uris": args.keep_data_uris}
    if args.audio_language:
        convert_options["language"] = args.audio_language

    try:
        result = MarkItDown(**options).convert(args.source, **convert_options)
    except Exception as exc:
        print(f"markitdown-plus: conversion failed: {type(exc).__name__}: {exc}", file=sys.stderr)
        return 1

    if args.output:
        Path(args.output).write_text(result.markdown, encoding="utf-8", newline="\n")
    else:
        sys.stdout.write(result.markdown)
    return 0


if __name__ == "__main__":
    sys.exit(main())
