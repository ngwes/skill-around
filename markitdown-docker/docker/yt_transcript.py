#!/usr/bin/env python3
"""yt-transcript: save markitdown's output for a YouTube video under the video's title.

The file is named after the title with spaces turned into "-", for example
"7 agent orchestration patterns backed by research" becomes
"7-agent-orchestration-patterns-backed-by-research.md".
"""
from __future__ import annotations

import argparse
import json
import re
import sys
import unicodedata
from pathlib import Path
from urllib.parse import parse_qs, urlparse

# Characters Windows refuses in file names. The output folder is usually a
# Windows folder mounted into the container, so they cannot be kept.
_ILLEGAL = re.compile(r'[<>:"/\\|?*\x00-\x1f\x7f]')
_RESERVED = {"CON", "PRN", "AUX", "NUL"} | {f"{p}{i}" for p in ("COM", "LPT") for i in range(1, 10)}
_MAX_NAME_BYTES = 200
_TRANSCRIPT_MARKER = "\n### Transcript\n"
_YOUTUBE_HOSTS = {"youtube.com", "www.youtube.com", "m.youtube.com", "music.youtube.com"}


def video_id(url: str) -> str | None:
    """Return the video id from any common YouTube URL form, or from a bare id."""
    url = url.strip()
    if re.fullmatch(r"[A-Za-z0-9_-]{11}", url):
        return url
    parsed = urlparse(url if "://" in url else "https://" + url)
    host = (parsed.hostname or "").lower()
    parts = [p for p in parsed.path.split("/") if p]
    if host in {"youtu.be", "www.youtu.be"}:
        return parts[0] if parts else None
    if host in _YOUTUBE_HOSTS:
        if parts[:1] == ["watch"]:
            return parse_qs(parsed.query).get("v", [None])[0]
        if len(parts) >= 2 and parts[0] in {"shorts", "embed", "live", "v"}:
            return parts[1]
    return None


def title_to_filename(title: str, fallback: str) -> str:
    """Title with spaces replaced by "-", minus what a file name cannot hold."""
    name = unicodedata.normalize("NFC", title)
    name = re.sub(r"\s", " ", name)  # tabs and newlines count as spaces, not as illegal characters
    name = _ILLEGAL.sub("", name).strip()
    name = re.sub(r" +", "-", name)
    name = name.strip(".")  # Windows drops trailing dots; a leading dot hides the file
    while len(name.encode("utf-8")) > _MAX_NAME_BYTES:
        name = name[:-1]
    if not name or name.upper() in _RESERVED:
        return fallback
    return name


def explain_missing_transcript(vid: str) -> str:
    """Ask youtube-transcript-api directly so the real reason is visible."""
    try:
        from youtube_transcript_api import YouTubeTranscriptApi

        available = [t.language_code for t in YouTubeTranscriptApi().list(vid)]
    except Exception as exc:  # the library has a specific exception per cause
        # Its messages read "...most likely caused by: <cause> If you are sure...".
        message = " ".join(str(exc).split())
        if "caused by:" in message:
            message = message.split("caused by:", 1)[1].split("If you are sure", 1)[0].strip()
        return f"{type(exc).__name__}: {message[:400]}"
    if available:
        return "transcripts exist in: " + ", ".join(available) + " (retry with --lang <code>)"
    return "the video has no captions"


def _base(code: str) -> str:
    return code.split("-")[0].split("_")[0].lower()


def original_audio_language(vid: str) -> str | None:
    """The language of the video's original audio track, from the watch page.

    A video that YouTube dubs automatically has one audio track per language,
    and the original is the one marked as default (e.g. id "it.4", "Italian
    original"). A video with a single audio track carries no such marker.
    """
    try:
        import requests

        html = requests.get(
            f"https://www.youtube.com/watch?v={vid}",
            headers={"Accept-Language": "en-US,en;q=0.9"},
            timeout=30,
        ).text
        start = html.index("ytInitialPlayerResponse")
        start = html.index("{", start)
        player, _ = json.JSONDecoder().raw_decode(html, start)
    except Exception:
        return None
    for fmt in player.get("streamingData", {}).get("adaptiveFormats", []):
        track = fmt.get("audioTrack") or {}
        if track.get("audioIsDefault") and track.get("id"):
            return _base(track["id"].split(".")[0])
    return None


def spoken_language(vid: str) -> list[str] | None:
    """Caption languages to ask for so the transcript is in the spoken language.

    markitdown asks for English by default. For a video in another language it
    then gets either the captions of YouTube's English dub or an automatic
    translation, not what was actually said. Human captions in the spoken
    language come first, then the automatic ones. Returns None when the spoken
    language cannot be established; markitdown's default then applies.
    """
    try:
        from youtube_transcript_api import YouTubeTranscriptApi

        transcripts = list(YouTubeTranscriptApi().list(vid))
    except Exception:
        return None
    spoken = original_audio_language(vid)
    if spoken is None:
        generated = {_base(t.language_code) for t in transcripts if t.is_generated}
        if len(generated) != 1:  # several dubs, or none: no way to tell the original
            return None
        spoken = generated.pop()
    codes = [t.language_code for t in transcripts if _base(t.language_code) == spoken]
    codes.sort(key=lambda c: next(t.is_generated for t in transcripts if t.language_code == c))
    return codes or None


def main() -> int:
    parser = argparse.ArgumentParser(
        prog="yt-transcript",
        description="Convert a YouTube video to Markdown with markitdown and save it "
        "as <video title with spaces replaced by '-'>.md",
    )
    parser.add_argument("url", help="YouTube URL (watch, youtu.be, shorts, embed, live) or a bare video id")
    parser.add_argument("-o", "--out-dir", default="/out", help="folder to write into (default: /out)")
    parser.add_argument(
        "-l", "--lang", nargs="+", metavar="CODE",
        help="transcript languages in order of preference, e.g. --lang it en "
        "(default: the language spoken in the video, as captioned by YouTube)",
    )
    parser.add_argument(
        "--transcript-only", action="store_true",
        help="write only the transcript text, without title, metadata and description",
    )
    args = parser.parse_args()

    vid = video_id(args.url)
    if not vid:
        print(f"yt-transcript: not a YouTube video URL: {args.url}", file=sys.stderr)
        return 2

    out_dir = Path(args.out_dir)
    if not out_dir.is_dir():
        print(
            f"yt-transcript: {out_dir} does not exist. Mount the host output folder there, "
            f'e.g. docker run -v "C:\\some\\folder:{out_dir}" ...',
            file=sys.stderr,
        )
        return 2

    from markitdown import MarkItDown

    # Playlist, timestamp and tracking parameters are irrelevant to the transcript.
    url = f"https://www.youtube.com/watch?v={vid}"
    languages = args.lang or spoken_language(vid)
    kwargs = {"youtube_transcript_languages": languages} if languages else {}
    try:
        result = MarkItDown().convert(url, **kwargs)
    except Exception as exc:
        print(f"yt-transcript: conversion failed: {type(exc).__name__}: {exc}", file=sys.stderr)
        print(f"yt-transcript: {explain_missing_transcript(vid)}", file=sys.stderr)
        return 3

    markdown = result.markdown
    if _TRANSCRIPT_MARKER not in markdown:
        # markitdown fell back to a plain page dump: writing it would look like success.
        print("yt-transcript: no transcript in the result, nothing written.", file=sys.stderr)
        print(f"yt-transcript: {explain_missing_transcript(vid)}", file=sys.stderr)
        return 3

    title = (result.title or "").strip()
    if title.endswith(" - YouTube"):
        title = title[: -len(" - YouTube")].strip()

    if args.transcript_only:
        content = markdown.rsplit(_TRANSCRIPT_MARKER, 1)[1].strip() + "\n"
    else:
        content = markdown.rstrip() + "\n"

    path = out_dir / f"{title_to_filename(title, fallback=vid)}.md"
    path.write_text(content, encoding="utf-8", newline="\n")

    print(f"title: {title or '(none, used the video id)'}")
    print(f"file: {path.name}")
    print(f"languages asked: {', '.join(languages) if languages else 'markitdown default (en)'}")
    print(f"chars: {len(content)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
