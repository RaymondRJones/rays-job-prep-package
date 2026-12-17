#!/bin/bash
# Turn an interview recording into a timestamped transcript and whiteboard frames.
#
# Usage: extract.sh <video-or-audio-file> <workdir> [whisper-model]
#
# Produces in <workdir>:
#   transcript.md      one paragraph per 30 seconds, prefixed [mm:ss]
#   whisper/           raw Whisper output (txt, srt, tsv, json, vtt)
#   frames/f_NNN.jpg   one frame per minute, in order
#   sheet_N.jpg        contact sheets, 12 frames each, for a quick visual pass
#
# Needs ffmpeg and the openai-whisper CLI. Transcription runs at roughly 3x
# real time on CPU with small.en, so run this in the background for long files.
set -euo pipefail

if [ $# -lt 2 ]; then
  echo "usage: $0 <video-or-audio-file> <workdir> [whisper-model]" >&2
  exit 1
fi

src="$1"
work="$2"
model="${3:-small.en}"

command -v ffmpeg >/dev/null || { echo "ffmpeg not found" >&2; exit 1; }
command -v whisper >/dev/null || { echo "whisper CLI not found (pip install openai-whisper)" >&2; exit 1; }

mkdir -p "$work/frames" "$work/whisper"

ffmpeg -v error -y -i "$src" -vn -ac 1 -ar 16000 "$work/audio.wav"

if ffprobe -v error -select_streams v:0 -show_entries stream=codec_type -of csv=p=0 "$src" | grep -q video; then
  ffmpeg -v error -y -i "$src" -vf "fps=1/60,scale=1280:-1" -q:v 3 "$work/frames/f_%03d.jpg"
  ffmpeg -v error -y -i "$work/frames/f_%03d.jpg" -vf "scale=640:-1,tile=3x4" -q:v 3 "$work/sheet_%d.jpg"
  echo "frames: $(ls "$work/frames" | wc -l | tr -d ' ') (contact sheets: $work/sheet_*.jpg)"
  echo "enlarge a moment with:"
  echo "  ffmpeg -ss <seconds> -i \"$src\" -frames:v 1 -vf \"scale=iw*2:-1:flags=lanczos\" -q:v 2 \"$work/zoom_<seconds>.jpg\""
fi

whisper "$work/audio.wav" --model "$model" --language en \
  --output_dir "$work/whisper" --output_format all --verbose False >/dev/null 2>&1

python3 -I - "$work/whisper/audio.tsv" "$work/transcript.md" <<'PY'
import csv, sys
rows = list(csv.reader(open(sys.argv[1]), delimiter="\t"))[1:]
out, cur, buf = [], -1, []
for start, _end, text in rows:
    block = int(start) // 30000
    if block != cur:
        if buf:
            out += [" ".join(buf), ""]
        cur, buf = block, ["**[%02d:%02d]**" % (block // 2, block % 2 * 30)]
    buf.append(text.strip())
if buf:
    out += [" ".join(buf), ""]
open(sys.argv[2], "w").write("\n".join(out))
PY

echo "transcript: $work/transcript.md"
