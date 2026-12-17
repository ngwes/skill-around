# markitdown in a container: every optional format extra, plus the system tools
# that the audio and image converters shell out to.
FROM python:3.12-slim

# ffmpeg  - pydub needs it to decode mp3/m4a/mp4 before speech transcription.
# exiftool - markitdown reads image and audio metadata through it when present.
RUN apt-get update \
 && apt-get install -y --no-install-recommends ffmpeg libimage-exiftool-perl \
 && rm -rf /var/lib/apt/lists/*

# Both are set by scripts/ensure.ps1 (-Version, -ExtraPip).
ARG MARKITDOWN_VERSION=""
ARG EXTRA_PIP=""

ENV PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PIP_ROOT_USER_ACTION=ignore \
    PYTHONUNBUFFERED=1 \
    PYTHONIOENCODING=utf-8

# openai is the client library markitdown expects for LLM image descriptions.
RUN pip install --no-cache-dir \
      "markitdown[all]${MARKITDOWN_VERSION:+==${MARKITDOWN_VERSION}}" \
      openai \
      ${EXTRA_PIP}

COPY yt_transcript.py /usr/local/bin/yt-transcript
COPY md_plus.py /usr/local/bin/markitdown-plus
# Strip CR so the shebangs still work if the files were checked out with CRLF.
RUN sed -i 's/\r$//' /usr/local/bin/yt-transcript /usr/local/bin/markitdown-plus \
 && chmod +x /usr/local/bin/yt-transcript /usr/local/bin/markitdown-plus

WORKDIR /work
CMD ["markitdown", "--help"]
