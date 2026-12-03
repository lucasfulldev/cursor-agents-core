#!/usr/bin/env bash
# Transcreve um áudio com whisper-cli. Converte ogg/opus antes: o decoder
# embutido falha em PTT do WhatsApp.
set -euo pipefail

if [[ $# -lt 1 || $# -gt 3 ]]; then
  echo "uso: transcrever.sh <audio> [idioma] [prompt]" >&2
  exit 2
fi

audio=$1
lang=${2:-pt}
prompt=${3:-}

if [[ ! -f "$audio" ]]; then
  echo "arquivo não encontrado: $audio" >&2
  exit 1
fi

whisper=$(command -v whisper-cli || true)
if [[ -z "$whisper" ]]; then
  echo "whisper-cli não está no PATH. Instale com: brew install whisper-cpp" >&2
  exit 127
fi

model_name=${WHISPER_MODEL:-ggml-small.bin}
cache=${WHISPER_CACHE:-"$HOME/.cache/whisper"}
model="$cache/$model_name"
mkdir -p "$cache"
if [[ ! -f "$model" ]]; then
  url="https://huggingface.co/ggerganov/whisper.cpp/resolve/main/${model_name}"
  echo "baixando ${model_name}" >&2
  curl -L --fail --retry 3 -A "Mozilla/5.0" -o "${model}.partial" "$url"
  mv "${model}.partial" "$model"
fi

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

ext=$(printf '%s' "${audio##*.}" | tr '[:upper:]' '[:lower:]')
case "$ext" in
  wav|flac|mp3) input=$audio ;;
  *)
    wav="$work/audio.wav"
    if command -v ffmpeg >/dev/null 2>&1; then
      ffmpeg -y -i "$audio" -ar 16000 -ac 1 -c:a pcm_s16le "$wav"
    else
      script_dir=$(cd "$(dirname "$0")" && pwd)
      python3 "$script_dir/ogg_para_wav.py" "$audio" "$wav"
    fi
    input=$wav
    ;;
esac

args=(-ng -t 8 -bs 1 -bo 1 -m "$model" -l "$lang" -nt -f "$input")
if [[ -n "$prompt" ]]; then
  args+=(--prompt "$prompt")
fi

"$whisper" "${args[@]}"
